package com.appdoggaebi.megaliferootback.domain.dto;

import lombok.Data;

import java.util.Map;

@Data
public class DtoInsuranceStatus {

    // 조직 계층
    private String businessUnit;
    private String headquarters;
    private String branch;
    private String center;
    private String team;
    private String employeeCode;
    private String employeeName;

    // 합계
    private Integer totalCount;
    private Long totalMonthlyPremium;
    private Long totalFirstPremium;
    private Long totalConverted;

    // ISR별 데이터: key=ISR코드, value=InsuranceMetrics
    private Map<String, InsuranceMetrics> insuranceData;

    @Data
    public static class InsuranceMetrics {
        private Integer count;
        private Long monthlyPremium;
        private Long firstPremium;
        private Long converted;
    }
}
