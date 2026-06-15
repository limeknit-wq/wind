package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.dto.AdvancedReportContext;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcAdvancedReport;
import com.appdoggaebi.megaliferootback.fc.domain.response.AdvancedReportResult;
import com.appdoggaebi.megaliferootback.fc.repository.FcAdvancedReportQdslRepository;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.Duration;
import java.time.LocalDateTime;
import java.util.Map;
import java.util.concurrent.CompletableFuture;

/**
 * AI 고급 보고서 lazy 생성 + 캐시 반환.
 *
 * <p>흐름 (사주풀이 패턴):
 * <ol>
 *   <li>FC 가 보고서 출력 시 POST 호출 → token 으로 캐시 lookup</li>
 *   <li>READY 면 캐시 그대로 반환</li>
 *   <li>없거나 90초 이상 PENDING 으로 stale → PENDING INSERT + 비동기 호출 트리거</li>
 *   <li>프론트는 PENDING 응답 받으면 3초 간격 폴링</li>
 * </ol>
 */
@Service
@RequiredArgsConstructor
public class FcAdvancedReportService {

    private static final Logger log = LoggerFactory.getLogger(FcAdvancedReportService.class);
    private static final Duration STALE_THRESHOLD = Duration.ofSeconds(90);

    private final FcAdvancedReportQdslRepository repository;
    private final FcAdvancedReportAsyncProcessor asyncProcessor;
    private final ObjectMapper mapper = new ObjectMapper();

    /** 보고서 출력 시 한 번 호출. 캐시 hit 면 즉시 결과, miss 면 PENDING + 비동기 트리거. */
    @Transactional
    public AdvancedReportResult getOrTrigger(String managerEmployeeCode, AdvancedReportContext context) {
        if (context == null || context.getSurveyToken() == null || context.getSurveyToken().isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "설문토큰이 필요합니다.");
        }
        String token = context.getSurveyToken();

        FcAdvancedReport row = repository.findOwnedByToken(managerEmployeeCode, token).orElse(null);

        if (row != null && row.isReady()) {
            return toResult(row);
        }

        // PENDING 인데 90초 넘은 stale 케이스 → 재호출 허용
        if (row != null && row.isPending()) {
            LocalDateTime updated = row.getModifiedAt();
            boolean stale = updated == null
                    || Duration.between(updated, LocalDateTime.now()).compareTo(STALE_THRESHOLD) > 0;
            if (!stale) {
                AdvancedReportResult r = new AdvancedReportResult();
                r.setStatus("PENDING");
                return r;
            }
            row.markPendingRetry();
        }

        // FAILED 또는 stale-pending → 재호출
        if (row != null && row.isFailed()) {
            row.markPendingRetry();
        }

        if (row == null) {
            row = FcAdvancedReport.createPending(managerEmployeeCode, token);
            repository.save(row);
        }
        final Long reportId = row.getId();

        // 비동기 트리거 — 호출자 트랜잭션과 분리 (asyncProcessor 가 REQUIRES_NEW)
        CompletableFuture.runAsync(() -> {
            try {
                asyncProcessor.process(reportId, context);
            } catch (Exception e) {
                log.error("[adv-report] async trigger failure id={}: {}", reportId, e.toString());
            }
        });

        AdvancedReportResult r = new AdvancedReportResult();
        r.setStatus("PENDING");
        return r;
    }

    /** READY row 의 응답JSON 을 result 로 풀어서 반환. */
    private AdvancedReportResult toResult(FcAdvancedReport row) {
        AdvancedReportResult r = new AdvancedReportResult();
        r.setStatus("READY");
        r.setModel(row.getModel());
        try {
            if (row.getResponseJson() != null) {
                Map<String, Object> merged = mapper.readValue(row.getResponseJson(),
                        new TypeReference<Map<String, Object>>() {});
                r.setSurveySummary(asMap(merged.get("surveySummary")));
                r.setPersonality(asMap(merged.get("personality")));
                r.setFinance(asMap(merged.get("finance")));
                r.setCareer(asMap(merged.get("career")));
                r.setFamily(asMap(merged.get("family")));
                r.setCoreConcern(asMap(merged.get("coreConcern")));
                Object generatedAt = merged.get("generatedAt");
                if (generatedAt instanceof String s) r.setGeneratedAt(s);
            }
        } catch (Exception e) {
            log.warn("[adv-report] toResult parse fail id={}: {}", row.getId(), e.toString());
        }
        return r;
    }

    @SuppressWarnings("unchecked")
    private static Map<String, Object> asMap(Object o) {
        return (o instanceof Map<?, ?>) ? (Map<String, Object>) o : null;
    }
}
