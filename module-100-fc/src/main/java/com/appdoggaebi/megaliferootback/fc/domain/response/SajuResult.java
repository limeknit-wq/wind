package com.appdoggaebi.megaliferootback.fc.domain.response;

import java.util.List;

/**
 * Gemini 호출 결과 — 프론트 InsuranceReport.estimates.saju 와 1:1 매핑.
 */
public class SajuResult {

    private Saju saju;
    private List<SajuCoverageInsight> coverageInsights;
    private String generatedAt;
    private String modelUsed;

    public Saju getSaju() { return saju; }
    public void setSaju(Saju saju) { this.saju = saju; }

    public List<SajuCoverageInsight> getCoverageInsights() { return coverageInsights; }
    public void setCoverageInsights(List<SajuCoverageInsight> coverageInsights) { this.coverageInsights = coverageInsights; }

    public String getGeneratedAt() { return generatedAt; }
    public void setGeneratedAt(String generatedAt) { this.generatedAt = generatedAt; }

    public String getModelUsed() { return modelUsed; }
    public void setModelUsed(String modelUsed) { this.modelUsed = modelUsed; }

    public static class Saju {
        private String general;
        private String health;
        private String business;
        private String finance;
        private String love;

        public String getGeneral() { return general; }
        public void setGeneral(String general) { this.general = general; }

        public String getHealth() { return health; }
        public void setHealth(String health) { this.health = health; }

        public String getBusiness() { return business; }
        public void setBusiness(String business) { this.business = business; }

        public String getFinance() { return finance; }
        public void setFinance(String finance) { this.finance = finance; }

        public String getLove() { return love; }
        public void setLove(String love) { this.love = love; }
    }
}
