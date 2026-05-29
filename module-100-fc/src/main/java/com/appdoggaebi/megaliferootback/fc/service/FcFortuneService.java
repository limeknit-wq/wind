package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcFortune;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcFortuneStatus;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcFortuneDetail;
import com.appdoggaebi.megaliferootback.fc.repository.FcFortuneQdslRepository;
import jakarta.persistence.EntityManager;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.concurrent.CompletableFuture;

/**
 * FC 오늘의 운세 서비스 — lazy 생성 + DB 캐시.
 *
 * <ul>
 *   <li>{@link #getToday(String)} — 본인 오늘 운세. 없으면 PENDING INSERT + Gemini 비동기 호출 트리거.</li>
 *   <li>{@link #retry(String)} — FAILED 또는 stale PENDING 상태 row 를 PENDING 으로 리셋 + Gemini 재호출.</li>
 * </ul>
 *
 * <p>비동기 처리는 {@link FcFortuneAsyncProcessor#processGemini} 를 {@code CompletableFuture.runAsync} 로 실행.
 * 프록시 호출이라 @Transactional 정상 적용.
 *
 * <p>Stale pending: 90초 이상 PENDING 인 row 는 사실상 dead 상태로 보고 retry 가능.
 */
@Service
@RequiredArgsConstructor
public class FcFortuneService {

    private static final Logger log = LoggerFactory.getLogger(FcFortuneService.class);
    private static final DateTimeFormatter DATE_FMT = DateTimeFormatter.ofPattern("yyyyMMdd");
    private static final long STALE_PENDING_SECONDS = 90;

    private final FcFortuneQdslRepository repository;
    private final FcFortuneAsyncProcessor asyncProcessor;
    private final EntityManager em;

    // ── GET ────────────────────────────────────────────────

    @Transactional
    public FcFortuneDetail getToday(String employeeCode) {
        String todayYmd = LocalDate.now().format(DATE_FMT);
        FcFortune existing = repository.findByEmployeeAndDate(employeeCode, todayYmd).orElse(null);

        if (existing == null) {
            return triggerNew(employeeCode, todayYmd);
        }

        FcFortuneStatus st = existing.getStatusEnum();
        if (st == FcFortuneStatus.PENDING && isStale(existing)) {
            // dead PENDING → FAILED 로 마킹해 retry 가능 상태로 노출
            existing.markFailed("응답 대기 시간 초과 (" + STALE_PENDING_SECONDS + "초)");
            log.warn("[Fortune] stale PENDING → FAILED id={}", existing.getId());
            return toDetail(existing);
        }
        return toDetail(existing);
    }

    // ── POST retry ─────────────────────────────────────────

    @Transactional
    public FcFortuneDetail retry(String employeeCode) {
        String todayYmd = LocalDate.now().format(DATE_FMT);
        FcFortune existing = repository.findByEmployeeAndDate(employeeCode, todayYmd).orElse(null);
        if (existing == null) {
            // 없으면 새로 트리거
            return triggerNew(employeeCode, todayYmd);
        }
        FcFortuneStatus st = existing.getStatusEnum();
        if (st == FcFortuneStatus.READY) {
            return toDetail(existing);
        }
        if (st == FcFortuneStatus.PENDING && !isStale(existing)) {
            // 이미 진행 중이고 stale 도 아님 → 그냥 pending 응답
            return toDetail(existing);
        }
        // FAILED 또는 stale PENDING → 다시 PENDING 으로 reset + 재호출
        existing.markPendingRetry();
        triggerAsync(existing.getId(), employeeCode, todayYmd);
        log.info("[Fortune.retry] id={} employee={} date={}", existing.getId(), employeeCode, todayYmd);
        return toDetail(existing);
    }

    // ── 내부 ───────────────────────────────────────────────

    private FcFortuneDetail triggerNew(String employeeCode, String todayYmd) {
        FcFortune p = FcFortune.createPending(employeeCode, todayYmd);
        repository.save(p);
        // flush 해서 id 확보 (async 콜백이 즉시 findById 할 수 있음)
        em.flush();
        Long newId = p.getId();
        triggerAsync(newId, employeeCode, todayYmd);
        log.info("[Fortune.new] PENDING id={} employee={} date={}", newId, employeeCode, todayYmd);
        return toDetail(p);
    }

    private void triggerAsync(Long id, String employeeCode, String todayYmd) {
        String birthDate = lookupBirthDate(employeeCode);
        String today = todayYmd.substring(0, 4) + "-" + todayYmd.substring(4, 6) + "-" + todayYmd.substring(6);
        CompletableFuture.runAsync(() -> asyncProcessor.processGemini(id, birthDate, today))
                .exceptionally(ex -> { log.error("[Fortune.async] uncaught", ex); return null; });
    }

    /**
     * 사원 생년월일 — 사원_상세1 native lookup. 없으면 null.
     * 사원_상세1.생년월일 컬럼은 yyyyMMdd 8자.
     */
    private String lookupBirthDate(String employeeCode) {
        try {
            Object result = em.createNativeQuery("SELECT 생년월일 FROM 사원_상세1 WHERE 사원코드 = :emp")
                    .setParameter("emp", employeeCode)
                    .getResultStream().findFirst().orElse(null);
            if (result == null) return null;
            String s = result.toString();
            if (s.length() != 8 || !s.matches("\\d{8}")) return null;
            return s.substring(0, 4) + "-" + s.substring(4, 6) + "-" + s.substring(6);
        } catch (Exception e) {
            log.warn("[Fortune] birthDate lookup fail emp={} : {}", employeeCode, e.toString());
            return null;
        }
    }

    private boolean isStale(FcFortune row) {
        return row.getModifiedAt() != null
                && row.getModifiedAt().isBefore(LocalDateTime.now().minusSeconds(STALE_PENDING_SECONDS));
    }

    private FcFortuneDetail toDetail(FcFortune row) {
        FcFortuneStatus st = row.getStatusEnum();
        String dateOut = row.getFortuneDate().substring(0, 4) + "-"
                + row.getFortuneDate().substring(4, 6) + "-"
                + row.getFortuneDate().substring(6);
        if (st == FcFortuneStatus.PENDING) {
            return new FcFortuneDetail("pending", dateOut,
                    null, null, null, null, null, null, null, null, null, null, null, null);
        }
        if (st == FcFortuneStatus.FAILED) {
            return new FcFortuneDetail("failed", dateOut,
                    null, null, null, null, null, null, null, null, null, null, null,
                    row.getFailureReason());
        }
        // READY
        FcFortuneDetail.LuckyColor color = (row.getLuckyColorName() != null || row.getLuckyColorHex() != null)
                ? new FcFortuneDetail.LuckyColor(row.getLuckyColorName(), row.getLuckyColorHex())
                : null;
        return new FcFortuneDetail("ready", dateOut,
                row.getOverallScore(), row.getOverall(), row.getSales(),
                row.getRelationship(), row.getWealth(), row.getHealth(),
                row.getAdvice(),
                color, row.getLuckyNumber(),
                row.getLuckyDirection(), row.getLuckyTime(),
                null);
    }
}
