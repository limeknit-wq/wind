package com.appdoggaebi.megaliferootback.fc.domain.response;

public class SajuCoverageInsight {

    private String concern;
    private String recommendation;
    /** "high" | "medium" | "low" */
    private String severity;

    public String getConcern() { return concern; }
    public void setConcern(String concern) { this.concern = concern; }

    public String getRecommendation() { return recommendation; }
    public void setRecommendation(String recommendation) { this.recommendation = recommendation; }

    public String getSeverity() { return severity; }
    public void setSeverity(String severity) { this.severity = severity; }
}
