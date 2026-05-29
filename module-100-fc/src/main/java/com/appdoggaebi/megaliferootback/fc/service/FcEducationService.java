package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.dto.FcEducationProgressUpdateRequest;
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
                    p == null || p.getCompletedAt() == null ? null : DT_FMT.format(p.getCompletedAt()),
                    p == null ? null : p.getMaxReachedSeconds(),
                    p == null ? null : p.getLastPositionSeconds(),
                    p == null ? null : p.getVideoDurationSeconds(),
                    p == null || p.getLastWatchedAt() == null ? null : DT_FMT.format(p.getLastWatchedAt())
            );
        }).toList();
    }

    // ── 강 단위 진도 update (lazy upsert) ─────────────────────────

    /**
     * 강 단위 진도 update.
     * <p>두 가지 모드 지원 (요청에 둘 다 보낼 수도, 하나만 보낼 수도 있음):
     * <ul>
     *   <li>position+duration: Player tick. maxReached = max(기존, position), lastPosition = position.
     *       maxReached/duration ≥ 0.9 면 자동 완료.</li>
     *   <li>completed: 명시적 완료 토글 (기존 호환).</li>
     * </ul>
     * 둘 다 있으면 position 적용 후 completed 로 덮어쓰기 (사용자 의도 우선).
     */
    @Transactional
    public void updateLessonProgress(String employeeCode, Long purchaseId, Long lessonId,
                                     FcEducationProgressUpdateRequest req) {
        FcEducationPurchase purchase = purchaseRepository.findById(purchaseId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "구매 정보가 없습니다"));
        if (!purchase.isOwnedBy(employeeCode)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "구매 정보가 없습니다");
        }
        // 강이 해당 상품에 속하는지 공용에서 검증 (메타만 필요해 공개 get 사용)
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

        if (req.positionSeconds() != null) {
            p.updatePosition(req.positionSeconds(), req.durationSeconds());
        }
        if (req.completed() != null) {
            if (Boolean.TRUE.equals(req.completed())) p.markCompleted();
            else p.markIncomplete();
        }

        // 진도율 시간 가중 재계산
        purchase.recomputeProgress(buildLessonRatios(prod, purchaseId), prod.lessons().size());
    }

    /**
     * 강 별 시청 비율 리스트 만들기.
     * 비율 = min(maxReached / duration, 1.0). 완료된 강은 1.0. progress 없는 강은 0.0.
     * duration 우선순위: progress.videoDurationSeconds → root-common lesson.duration(String) 파싱.
     */
    private java.util.List<Double> buildLessonRatios(RcEducationProductDetail prod, Long purchaseId) {
        Map<Long, FcEducationProgress> progressMap = progressRepository.findByPurchaseId(purchaseId).stream()
                .collect(Collectors.toMap(FcEducationProgress::getEducationLessonId, x -> x));
        java.util.List<Double> ratios = new java.util.ArrayList<>(prod.lessons().size());
        for (RcEducationLesson l : prod.lessons()) {
            FcEducationProgress pr = progressMap.get(l.id());
            if (pr == null) { ratios.add(0.0); continue; }
            if (pr.isCompleted()) { ratios.add(1.0); continue; }
            Integer max = pr.getMaxReachedSeconds();
            if (max == null || max <= 0) { ratios.add(0.0); continue; }
            int duration = pr.getVideoDurationSeconds() != null && pr.getVideoDurationSeconds() > 0
                    ? pr.getVideoDurationSeconds()
                    : parseDurationToSeconds(l.duration());
            ratios.add(duration > 0 ? Math.min(1.0, max * 1.0 / duration) : 0.0);
        }
        return ratios;
    }

    /** "MM:SS" 또는 "HH:MM:SS" → 초. 파싱 실패 시 0. */
    static int parseDurationToSeconds(String s) {
        if (s == null || s.isBlank()) return 0;
        try {
            String[] parts = s.trim().split(":");
            if (parts.length == 2) {
                return Integer.parseInt(parts[0]) * 60 + Integer.parseInt(parts[1]);
            }
            if (parts.length == 3) {
                return Integer.parseInt(parts[0]) * 3600 + Integer.parseInt(parts[1]) * 60 + Integer.parseInt(parts[2]);
            }
        } catch (NumberFormatException ignore) {}
        return 0;
    }
}
