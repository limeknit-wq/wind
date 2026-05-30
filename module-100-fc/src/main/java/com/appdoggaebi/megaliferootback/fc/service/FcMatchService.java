package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomer;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomerContact;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcMatch;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcMatchStatus;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcMatchDetail;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerContactQdslRepository;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerQdslRepository;
import com.appdoggaebi.megaliferootback.fc.repository.FcMatchQdslRepository;
import jakarta.persistence.EntityManager;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import java.util.concurrent.CompletableFuture;
import java.util.stream.Collectors;

/**
 * FC 영업궁합 서비스 — lazy 생성 + DB 캐시 + 변경 (운세 패턴 동일).
 *
 * <ul>
 *   <li>{@link #getToday(String)} — 본인 오늘 매칭. 없으면 selector → PENDING INSERT → Gemini 비동기. 본인 고객 0건이면 status="empty".</li>
 *   <li>{@link #retry(String)} — FAILED 또는 stale PENDING → 재호출.</li>
 *   <li>{@link #changeCustomer(String, Long)} — 다른 고객 선택. 같은 row UPDATE + Gemini 재호출. 같은 customerId 재선택 시 캐시 그대로 반환.</li>
 * </ul>
 *
 * <p>Stale pending: 90초 임계.
 */
@Service
@RequiredArgsConstructor
public class FcMatchService {

    private static final Logger log = LoggerFactory.getLogger(FcMatchService.class);
    private static final DateTimeFormatter DATE_FMT = DateTimeFormatter.ofPattern("yyyyMMdd");
    private static final DateTimeFormatter DT_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");
    private static final long STALE_PENDING_SECONDS = 90;

    private final FcMatchQdslRepository matchRepository;
    private final FcCustomerQdslRepository customerRepository;
    private final FcCustomerContactQdslRepository contactRepository;
    private final FcMatchCandidateSelector selector;
    private final FcMatchAsyncProcessor asyncProcessor;
    private final EntityManager em;

    // ── GET ────────────────────────────────────────────────

    @Transactional
    public FcMatchDetail getToday(String managerEmployeeCode) {
        String todayYmd = LocalDate.now().format(DATE_FMT);
        FcMatch existing = matchRepository.findByManagerAndDate(managerEmployeeCode, todayYmd).orElse(null);

        if (existing == null) {
            return triggerNew(managerEmployeeCode, todayYmd);
        }

        FcMatchStatus st = existing.getStatusEnum();
        if (st == FcMatchStatus.PENDING && isStale(existing)) {
            existing.markFailed("응답 대기 시간 초과 (" + STALE_PENDING_SECONDS + "초)");
            log.warn("[Match] stale PENDING → FAILED id={}", existing.getId());
            return toDetail(existing);
        }
        return toDetail(existing);
    }

    // ── POST retry ─────────────────────────────────────────

    @Transactional
    public FcMatchDetail retry(String managerEmployeeCode) {
        String todayYmd = LocalDate.now().format(DATE_FMT);
        FcMatch existing = matchRepository.findByManagerAndDate(managerEmployeeCode, todayYmd).orElse(null);
        if (existing == null) {
            return triggerNew(managerEmployeeCode, todayYmd);
        }
        FcMatchStatus st = existing.getStatusEnum();
        if (st == FcMatchStatus.READY) {
            return toDetail(existing);
        }
        if (st == FcMatchStatus.PENDING && !isStale(existing)) {
            return toDetail(existing);
        }
        existing.markPendingRetry();
        triggerAsync(existing.getId());
        log.info("[Match.retry] id={} manager={}", existing.getId(), managerEmployeeCode);
        return toDetail(existing);
    }

    // ── POST change ────────────────────────────────────────

    /** 변경 버튼: 다른 고객 선택. 같은 customerId 재선택 시 캐시 그대로. */
    @Transactional
    public FcMatchDetail changeCustomer(String managerEmployeeCode, Long newCustomerId) {
        if (newCustomerId == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "customerId 필수");
        }
        // 본인 소유 검증 (selector 가 검증 + customer fetch)
        FcCustomer customer = selector.findOwnedCustomer(managerEmployeeCode, newCustomerId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "고객을 찾을 수 없습니다."));

        String todayYmd = LocalDate.now().format(DATE_FMT);
        FcMatch existing = matchRepository.findByManagerAndDate(managerEmployeeCode, todayYmd).orElse(null);

        if (existing == null) {
            // 변경 호출인데 오늘 row 가 없으면 그냥 신규 PENDING 으로 생성
            FcMatch p = FcMatch.createPending(managerEmployeeCode, todayYmd, customer.getId());
            matchRepository.save(p);
            em.flush();
            triggerAsync(p.getId());
            log.info("[Match.change.new] PENDING id={} manager={} customer={}", p.getId(), managerEmployeeCode, customer.getId());
            return toDetail(p);
        }

        // 같은 customer 재선택 + READY 면 캐시 그대로
        if (customer.getId().equals(existing.getCustomerId())
                && existing.getStatusEnum() == FcMatchStatus.READY) {
            log.info("[Match.change] cache hit id={} customer={}", existing.getId(), customer.getId());
            return toDetail(existing);
        }
        // 그 외엔 고객 교체 + 재호출
        existing.changeCustomer(customer.getId());
        triggerAsync(existing.getId());
        log.info("[Match.change] id={} → customer={}", existing.getId(), customer.getId());
        return toDetail(existing);
    }

    // ── 내부 ───────────────────────────────────────────────

    private FcMatchDetail triggerNew(String managerEmployeeCode, String todayYmd) {
        Long pickedCustomerId = selector.pickTopCustomerId(managerEmployeeCode).orElse(null);
        if (pickedCustomerId == null) {
            // 본인 고객 0건 — 빈 카드
            return new FcMatchDetail("empty", null, null, null, null,
                    null, null, null, null, null, null, null, null);
        }
        FcMatch p = FcMatch.createPending(managerEmployeeCode, todayYmd, pickedCustomerId);
        matchRepository.save(p);
        em.flush();
        triggerAsync(p.getId());
        log.info("[Match.new] PENDING id={} manager={} customer={}", p.getId(), managerEmployeeCode, pickedCustomerId);
        return toDetail(p);
    }

    private void triggerAsync(Long matchId) {
        CompletableFuture.runAsync(() -> asyncProcessor.processGemini(matchId))
                .exceptionally(ex -> { log.error("[Match.async] uncaught", ex); return null; });
    }

    private boolean isStale(FcMatch row) {
        return row.getModifiedAt() != null
                && row.getModifiedAt().isBefore(LocalDateTime.now().minusSeconds(STALE_PENDING_SECONDS));
    }

    private FcMatchDetail toDetail(FcMatch row) {
        FcMatchStatus st = row.getStatusEnum();
        // 고객 메타 (이름/진행상태/최근 접촉일) — PENDING/READY/FAILED 모두 채워서 카드 즉시 표시 가능하게
        FcCustomer customer = row.getCustomerId() == null ? null
                : customerRepository.findOwnedById(row.getCustomerId(), row.getManagerEmployeeCode()).orElse(null);
        String customerName = customer == null ? null : customer.getName();
        String customerStatus = customer == null ? null : customer.getProgressStatus();
        String lastContact = (customer == null) ? null : lookupLastContact(customer.getId());

        String registeredAt = row.getRegisteredAt() == null ? null : row.getRegisteredAt().format(DT_FMT);

        if (st == FcMatchStatus.PENDING) {
            return new FcMatchDetail("pending",
                    row.getCustomerId(), customerName, customerStatus, lastContact,
                    null, null, null, null, null, null, null, registeredAt);
        }
        if (st == FcMatchStatus.FAILED) {
            return new FcMatchDetail("failed",
                    row.getCustomerId(), customerName, customerStatus, lastContact,
                    null, null, null, null, null, null, row.getFailureReason(), registeredAt);
        }
        // READY
        List<String> traits = splitTraits(row.getTraits());
        return new FcMatchDetail("ready",
                row.getCustomerId(), customerName, customerStatus, lastContact,
                row.getExpectedSuccessRate(), row.getMatchScore(),
                traits, row.getProductSuggestion(),
                row.getStrategy(), row.getCaution(),
                null, registeredAt);
    }

    private String lookupLastContact(Long customerId) {
        List<FcCustomerContact> all = contactRepository.findByCustomerIdAsc(customerId);
        if (all == null || all.isEmpty()) return null;
        FcCustomerContact last = all.get(all.size() - 1);
        return last.getContactedAt() == null ? null : last.getContactedAt().format(DT_FMT);
    }

    private List<String> splitTraits(String csv) {
        if (csv == null || csv.isBlank()) return Collections.emptyList();
        return Arrays.stream(csv.split(","))
                .map(String::trim)
                .filter(s -> !s.isEmpty())
                .collect(Collectors.toList());
    }
}
