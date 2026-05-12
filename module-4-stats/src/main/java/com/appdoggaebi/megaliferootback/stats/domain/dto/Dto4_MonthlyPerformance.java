package com.appdoggaebi.megaliferootback.stats.domain.dto;

import lombok.Data;

import java.util.Map;

@Data
public class Dto4_MonthlyPerformance {

    private String performanceMonth;
    private String label;  // YYYY-MM 형식 (프론트 구분 컬럼용)

    // 전체 합계
    private Integer totalCount;
    private Long totalMonthlyPremium;   // 월납화보험료
    private Long totalFirstPremium;     // 월초보험료 (초회보험료)
    private Long totalConverted;        // 환산보험료

    // 생보 합계
    private Integer lifeCount;
    private Long lifeMonthlyPremium;
    private Long lifeFirstPremium;
    private Long lifeConverted;

    // 손보 합계
    private Integer nonLifeCount;
    private Long nonLifeMonthlyPremium;
    private Long nonLifeFirstPremium;
    private Long nonLifeConverted;

    // ISR별 데이터: key=ISR코드, value=InsuranceMetrics
    private Map<String, Dto3_InsuranceStatus.InsuranceMetrics> insuranceData;
}
