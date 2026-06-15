package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.dto.AdvancedReportContext;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcAdvancedReport;
import com.appdoggaebi.megaliferootback.fc.external.GeminiClient;
import com.appdoggaebi.megaliferootback.fc.repository.FcAdvancedReportQdslRepository;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.concurrent.CompletableFuture;

/**
 * AI 고급 보고서 — Gemini Pro 3-way 병렬 호출 + DB 업데이트.
 *
 * <p>{@link FcAdvancedReportService#triggerAsync} 에서 {@code CompletableFuture.runAsync()} 로 호출.
 * Spring 프록시 통해서 호출돼야 @Transactional REQUIRES_NEW 가 적용되므로 별도 빈으로 분리.
 *
 * <p>3-way 합성 후 단일 JSON 으로 응답JSON 컬럼에 저장.
 */
@Component
@RequiredArgsConstructor
public class FcAdvancedReportAsyncProcessor {

    private static final Logger log = LoggerFactory.getLogger(FcAdvancedReportAsyncProcessor.class);

    private final FcAdvancedReportQdslRepository repository;
    private final AdvancedReportPromptBuilder promptBuilder;
    private final GeminiClient geminiClient;
    private final ObjectMapper mapper = new ObjectMapper();

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void process(Long reportId, AdvancedReportContext context) {
        FcAdvancedReport row = repository.findById(reportId).orElse(null);
        if (row == null) {
            log.warn("[adv-report.async] row not found id={}", reportId);
            return;
        }
        final FcAdvancedReport target = row;

        log.info("[adv-report.async] start id={} manager={} token={}",
                reportId, target.getManagerEmployeeCode(), target.getSurveyToken());

        try {
            String prompt1 = promptBuilder.buildPersonalityAndSummary(context);
            String prompt2 = promptBuilder.buildFinanceAndCareer(context);
            String prompt3 = promptBuilder.buildFamilyAndCoreConcern(context);

            CompletableFuture<GeminiClient.Result> f1 =
                    CompletableFuture.supplyAsync(() -> geminiClient.generatePro(prompt1));
            CompletableFuture<GeminiClient.Result> f2 =
                    CompletableFuture.supplyAsync(() -> geminiClient.generatePro(prompt2));
            CompletableFuture<GeminiClient.Result> f3 =
                    CompletableFuture.supplyAsync(() -> geminiClient.generatePro(prompt3));

            GeminiClient.Result r1 = f1.join();
            GeminiClient.Result r2 = f2.join();
            GeminiClient.Result r3 = f3.join();

            Map<String, Object> merged = mergeResponses(r1, r2, r3);
            if (merged == null || merged.isEmpty()) {
                target.markFailed("Gemini 응답 없음 또는 파싱 실패");
                log.warn("[adv-report.async] empty/parse-fail id={}", reportId);
                return;
            }
            merged.put("generatedAt", Instant.now().toString());

            String json = mapper.writeValueAsString(merged);
            String model = r1 != null ? r1.modelUsed
                    : r2 != null ? r2.modelUsed
                    : r3 != null ? r3.modelUsed : "unknown";
            target.markReady(json, model);
            log.info("[adv-report.async] ready id={} model={}", reportId, model);
        } catch (Exception e) {
            target.markFailed(e.getMessage());
            log.error("[adv-report.async] failure id={} : {}", reportId, e.toString());
        }
    }

    /** 3개 응답을 단일 Map 으로 머지. 각 응답이 자체 섹션 키 보유 (personality / surveySummary / finance / career / family / coreConcern). */
    @SuppressWarnings("unchecked")
    private Map<String, Object> mergeResponses(GeminiClient.Result... results) {
        Map<String, Object> merged = new LinkedHashMap<>();
        for (GeminiClient.Result r : results) {
            if (r == null || r.text == null) continue;
            try {
                JsonNode root = extractJson(r.text);
                if (root == null) continue;
                Map<String, Object> chunk = mapper.convertValue(root, new TypeReference<Map<String, Object>>() {});
                if (chunk != null) merged.putAll(chunk);
            } catch (Exception e) {
                log.warn("[adv-report.async] partial parse fail: {}", e.toString());
            }
        }
        return merged.isEmpty() ? null : merged;
    }

    /** Gemini 가 ```json``` 블록 포함해 줄 수도 있어 첫 { ~ 마지막 } 추출. */
    private JsonNode extractJson(String text) {
        try {
            int start = text.indexOf('{');
            int end = text.lastIndexOf('}');
            if (start < 0 || end < start) return null;
            String slice = text.substring(start, end + 1);
            return mapper.readTree(slice);
        } catch (Exception e) {
            return null;
        }
    }
}
