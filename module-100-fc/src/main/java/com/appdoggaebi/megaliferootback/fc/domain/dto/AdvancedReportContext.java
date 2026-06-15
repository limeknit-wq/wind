package com.appdoggaebi.megaliferootback.fc.domain.dto;

import java.util.Map;

/**
 * AI 고급 보고서 호출 컨텍스트 — 프론트가 보고서 출력 직전에 보내는 입력 데이터.
 *
 * <ul>
 *   <li>{@link #surveyToken} — FC_AI사전설문.토큰. 캐시 키.
 *   <li>{@link #customer} — 이름/성별/생년월일/나이/주소요약 (raw map, snake_case 키 그대로 받음)
 *   <li>{@link #survey} — FC_AI사전설문.응답JSON 의 envelope 그대로 (answers/customer/consents)
 *   <li>{@link #bioAge} — 프론트 산출 생체나이 요약 (bioAge / heartAge / organAges)
 *   <li>{@link #contractSummary} — 보유 보험계약 요약 (월보험료 합산 / 가입수 / 정액 vs 실손 비율)
 * </ul>
 *
 * <p>모든 필드 nullable. 누락 시 AI 가 "미지정" 으로 처리.
 */
public class AdvancedReportContext {

    private String surveyToken;
    private Map<String, Object> customer;
    private Map<String, Object> survey;
    private Map<String, Object> bioAge;
    private Map<String, Object> contractSummary;

    public String getSurveyToken() { return surveyToken; }
    public void setSurveyToken(String surveyToken) { this.surveyToken = surveyToken; }

    public Map<String, Object> getCustomer() { return customer; }
    public void setCustomer(Map<String, Object> customer) { this.customer = customer; }

    public Map<String, Object> getSurvey() { return survey; }
    public void setSurvey(Map<String, Object> survey) { this.survey = survey; }

    public Map<String, Object> getBioAge() { return bioAge; }
    public void setBioAge(Map<String, Object> bioAge) { this.bioAge = bioAge; }

    public Map<String, Object> getContractSummary() { return contractSummary; }
    public void setContractSummary(Map<String, Object> contractSummary) { this.contractSummary = contractSummary; }
}
