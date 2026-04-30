package com.appdoggaebi.megaliferootback.domain.dto;

import lombok.Data;

import java.util.Map;

@Data
public class DtoMonthlyPerformance {

    private String performanceMonth;

    // 합계
    private Integer contractCount;
    private Long totalPremium;
    private Long conversionPremium;
    private Long monthlyPremium;
    private Long firstPremium;

    // ISR별 데이터: key=ISR코드, value=InsuranceMetrics
    private Map<String, DtoInsuranceStatus.InsuranceMetrics> insuranceData;
}
