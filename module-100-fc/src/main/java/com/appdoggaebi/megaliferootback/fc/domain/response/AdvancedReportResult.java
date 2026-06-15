package com.appdoggaebi.megaliferootback.fc.domain.response;

import java.util.Map;

/**
 * AI 고급 보고서 응답 — Gemini 3-way 호출 합성 결과.
 *
 * <p>각 섹션은 프론트에서 보고서 페이지 1:1 매핑:
 * <ul>
 *   <li>{@code surveySummary} — INDEX 4 (설문 응답 요약 표)
 *   <li>{@code finance} — INDEX 5 재무·자산 코칭 (3 페이지)
 *   <li>{@code career} — INDEX 6 직업·커리어 분석 (2 페이지)
 *   <li>{@code personality} — INDEX 7 성향·가치관 분석 (1 페이지) + toneGuide
 *   <li>{@code family} — INDEX 8 가족·관계 분석 (1 페이지)
 *   <li>{@code coreConcern} — INDEX 14 핵심 고민 & AI 코칭 (2 페이지)
 * </ul>
 *
 * <p>각 섹션 내부 스키마는 PromptBuilder 의 JSON Schema 와 일치. 프론트가 그대로 렌더.
 */
public class AdvancedReportResult {

    private String status;          // 'READY' / 'PENDING' / 'FAILED'
    private String model;
    private String generatedAt;
    private String failureReason;

    private Map<String, Object> surveySummary;
    private Map<String, Object> personality;
    private Map<String, Object> finance;
    private Map<String, Object> career;
    private Map<String, Object> family;
    private Map<String, Object> coreConcern;

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getModel() { return model; }
    public void setModel(String model) { this.model = model; }

    public String getGeneratedAt() { return generatedAt; }
    public void setGeneratedAt(String generatedAt) { this.generatedAt = generatedAt; }

    public String getFailureReason() { return failureReason; }
    public void setFailureReason(String failureReason) { this.failureReason = failureReason; }

    public Map<String, Object> getSurveySummary() { return surveySummary; }
    public void setSurveySummary(Map<String, Object> surveySummary) { this.surveySummary = surveySummary; }

    public Map<String, Object> getPersonality() { return personality; }
    public void setPersonality(Map<String, Object> personality) { this.personality = personality; }

    public Map<String, Object> getFinance() { return finance; }
    public void setFinance(Map<String, Object> finance) { this.finance = finance; }

    public Map<String, Object> getCareer() { return career; }
    public void setCareer(Map<String, Object> career) { this.career = career; }

    public Map<String, Object> getFamily() { return family; }
    public void setFamily(Map<String, Object> family) { this.family = family; }

    public Map<String, Object> getCoreConcern() { return coreConcern; }
    public void setCoreConcern(Map<String, Object> coreConcern) { this.coreConcern = coreConcern; }
}
