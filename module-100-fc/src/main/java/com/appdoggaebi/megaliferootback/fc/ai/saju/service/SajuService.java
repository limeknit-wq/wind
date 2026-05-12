package com.appdoggaebi.megaliferootback.fc.ai.saju.service;

import com.appdoggaebi.megaliferootback.fc.ai.saju.client.GeminiClient;
import com.appdoggaebi.megaliferootback.fc.ai.saju.dto.SajuCoverageInsight;
import com.appdoggaebi.megaliferootback.fc.ai.saju.dto.SajuPromptContext;
import com.appdoggaebi.megaliferootback.fc.ai.saju.dto.SajuResult;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

@Service
public class SajuService {

    private static final Logger log = LoggerFactory.getLogger(SajuService.class);

    private final SajuPromptBuilder promptBuilder;
    private final GeminiClient geminiClient;
    private final ObjectMapper mapper = new ObjectMapper();

    public SajuService(SajuPromptBuilder promptBuilder, GeminiClient geminiClient) {
        this.promptBuilder = promptBuilder;
        this.geminiClient = geminiClient;
    }

    /**
     * @return Gemini 응답 파싱 결과. 전부 실패 시 null (프론트는 placeholder 처리).
     */
    public SajuResult compute(SajuPromptContext context) {
        if (context == null) {
            throw new IllegalArgumentException("프롬프트 컨텍스트 누락");
        }
        String prompt = promptBuilder.build(context);
        GeminiClient.Result raw = geminiClient.generate(prompt);
        if (raw == null) return null;

        try {
            JsonNode root = mapper.readTree(raw.text);
            JsonNode sajuNode = root.get("saju");
            JsonNode insightsNode = root.get("coverageInsights");
            if (sajuNode == null || insightsNode == null) {
                log.warn("[saju] {} 응답 스키마 오류 (saju 또는 coverageInsights 누락)", raw.modelUsed);
                return null;
            }

            SajuResult result = new SajuResult();

            SajuResult.Saju saju = new SajuResult.Saju();
            saju.setGeneral(SajuPromptBuilder.stripHanja(textOf(sajuNode, "general")));
            saju.setHealth(SajuPromptBuilder.stripHanja(textOf(sajuNode, "health")));
            saju.setBusiness(SajuPromptBuilder.stripHanja(textOf(sajuNode, "business")));
            saju.setFinance(SajuPromptBuilder.stripHanja(textOf(sajuNode, "finance")));
            saju.setLove(SajuPromptBuilder.stripHanja(textOf(sajuNode, "love")));
            result.setSaju(saju);

            List<SajuCoverageInsight> insights = new ArrayList<>();
            if (insightsNode.isArray()) {
                for (JsonNode n : insightsNode) {
                    SajuCoverageInsight it = new SajuCoverageInsight();
                    it.setConcern(SajuPromptBuilder.stripHanja(textOf(n, "concern")));
                    it.setRecommendation(SajuPromptBuilder.stripHanja(textOf(n, "recommendation")));
                    it.setSeverity(textOf(n, "severity"));
                    insights.add(it);
                }
            }
            result.setCoverageInsights(insights);

            result.setGeneratedAt(Instant.now().toString());
            result.setModelUsed(raw.modelUsed);
            return result;
        } catch (Exception e) {
            log.warn("[saju] 응답 JSON 파싱 실패: {}", e.getMessage());
            return null;
        }
    }

    private static String textOf(JsonNode node, String field) {
        if (node == null) return null;
        JsonNode v = node.get(field);
        return v == null || v.isNull() ? null : v.asText();
    }
}
