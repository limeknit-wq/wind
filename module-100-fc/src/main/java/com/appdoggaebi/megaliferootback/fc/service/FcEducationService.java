package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcEducationProgress;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcEducationPurchase;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcEducationLessonProgress;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcEducationPurchaseItem;
import com.appdoggaebi.megaliferootback.fc.repository.FcEducationProgressQdslRepository;
import com.appdoggaebi.megaliferootback.fc.repository.FcEducationPurchaseQdslRepository;
import com.appdoggaebi.megaliferootback.rcproxy.education.external.RootCommonEducationClient;
import com.appdoggaebi.megaliferootback.rcproxy.education.external.dto.RcEducationLesson;
import com.appdoggaebi.megaliferootback.rcproxy.education.external.dto.RcEducationProductDetail;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * 내 강의실 + 강별 진도. 결제 confirm 시 FcEducationPurchase INSERT 는 FcPaymentService 에서 호출.
 * 본 서비스는 조회 + 진도 update 만 담당.
 */
@Service
@RequiredArgsConstructor
public class FcEducationService {

    private static final Logger log = LoggerFactory.getLogger(FcEducationService.class);
    private static final DateTimeFormatter DT_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    private final FcEducationPurchaseQdslRepository purchaseRepository;
    private final FcEducationProgressQdslRepository progressRepository;
    private final RootCommonEducationClient educationClient;

    // ── 내 강의실 ────────────────────────────────────────────────

    /** 내 구매 목록 + 공용 카탈로그 메타(강사/썸네일/총강수/총시간) 머지. */
    @Transactional(readOnly = true)
    public List<FcEducationPurchaseItem> listMyPurchases(String employeeCode) {
        List<FcEducationPurchase> rows = purchaseRepository.findAllByOwner(employeeCode);
        if (rows.isEmpty()) return List.of();
        // 공용에서 각 상품 상세 fetch (병렬은 별 의미 없고 직렬 — 강의실은 자주 보는 데이터 X)
        Map<Long, RcEducationProductDetail> productMap = rows.stream()
                .map(FcEducationPurchase::getEducationProductId)
                .distinct()
                .collect(Collectors.toMap(id -> id, id -> {
                    try { return educationClient.get(id); }
                    catch (Exception e) {
                        log.warn("[FcEducation.listMyPurchases] product fetch fail id={} : {}", id, e.toString());
                        return null;
                    }
                }));
        return rows.stream().map(p -> {
            RcEducationProductDetail prod = productMap.get(p.getEducationProductId());
            return new FcEducationPurchaseItem(
                    p.getId(),
                    p.getEducationProductId(),
                    p.getEducationProductTitle(), // 구매 시점 스냅샷
                    prod == null ? null : prod.instructor(),
                    prod == null ? null : prod.thumbnailUrl(),
                    prod == null ? null : prod.totalLessons(),
                    prod == null ? null : prod.totalMinutes(),
                    p.getProgressPercent(),
                    p.getPurchasedAt() == null ? null : DT_FMT.format(p.getPurchasedAt()),
                    p.getAccessEndsAt() == null ? null : DT_FMT.format(p.getAccessEndsAt()),
                    p.getLastStudiedAt() == null ? null : DT_FMT.format(p.getLastStudiedAt())
            );
        }).toList();
    }

    // ── 강별 진도 (Player 사이드바) ──────────────────────────────

    /** 내 구매에 속한 강 리스트 + 각 강의 완료 여부. 공용에서 강 메타, FC 에서 진도 머지. */
    @Transactional(readOnly = true)
    public List<FcEducationLessonProgress> listLessons(String employeeCode, Long purchaseId) {
        FcEducationPurchase purchase = purchaseRepository.findById(purchaseId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "구매 정보가 없습니다"));
        if (!purchase.isOwnedBy(employeeCode)) {
            // 격리: 다른 사원 구매 ID 는 존재 자체 은닉
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "구매 정보가 없습니다");
        }
        RcEducationProductDetail prod;
        try {
            // 본인 구매 확인 후라 internal 엔드포인트로 fullView 호출 (muxPlaybackId 마스킹 없음)
            prod = educationClient.getInternal(purchase.getEducationProductId());
        } catch (Exception e) {
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY, "강의 카탈로그 조회 실패: " + e.getMessage());
        }
        Map<Long, FcEducationProgress> progressMap = progressRepository.findByPurchaseId(purchaseId).stream()
                .collect(Collectors.toMap(FcEducationProgress::getEducationLessonId, x -> x));
        if (prod.lessons() == null) return List.of();
        return prod.lessons().stream().map(l -> {
            FcEducationProgress p = progressMap.get(l.id());
            return new FcEducationLessonProgress(
                    l.id(), l.sequence(), l.title(), l.duration(),
                    Boolean.TRUE.equals(l.preview()),
                    l.muxPlaybackId(),  // 본인 구매 확인 + internal 호출 — 무조건 노출
                    l.muxStatus(),
                    p != null && p.isCompleted(),
                    p == null || p.getCompletedAt() == null ? null : DT_FMT.format(p.getCompletedAt())
            );
        }).toList();
    }

    // ── 강 단위 진도 update (lazy upsert) ─────────────────────────

    @Transactional
    public void updateLessonProgress(String employeeCode, Long purchaseId, Long lessonId, boolean completed) {
        FcEducationPurchase purchase = purchaseRepository.findById(purchaseId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "구매 정보가 없습니다"));
        if (!purchase.isOwnedBy(employeeCode)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "구매 정보가 없습니다");
        }
        // 강이 해당 상품에 속하는지 공용에서 검증
        RcEducationProductDetail prod;
        try {
            prod = educationClient.get(purchase.getEducationProductId());
        } catch (Exception e) {
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY, "강의 카탈로그 조회 실패");
        }
        boolean belongs = prod.lessons() != null
                && prod.lessons().stream().anyMatch(l -> l.id().equals(lessonId));
        if (!belongs) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "강이 해당 강의에 속하지 않습니다");
        }

        FcEducationProgress p = progressRepository.findByPurchaseAndLesson(purchaseId, lessonId)
                .orElseGet(() -> progressRepository.save(FcEducationProgress.create(purchaseId, lessonId)));
        if (completed) p.markCompleted(); else p.markIncomplete();

        // 진도율 재계산
        long total = prod.lessons() == null ? 0 : prod.lessons().size();
        long done = progressRepository.countCompletedByPurchaseId(purchaseId);
        purchase.recomputeProgress((int) done, (int) total);
    }
}
