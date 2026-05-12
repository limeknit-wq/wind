package com.appdoggaebi.megaliferootback.stats.domain.dto;

import lombok.Data;

import java.util.Map;

@Data
public class Dto3_InsuranceStatus {

    // 조직 계층
    private String businessUnitCode;
    private String businessUnit;           // 사업단명
    private String headquartersCode;
    private String headquartersName;       // 본부명
    private String branchCode;
    private String branchName;             // 지점명
    private String centerCode;
    private String centerName;             // 센터명
    private String storeCode;             // 점포코드
    private Integer storeLevel;            // 점포레벨 (1=사업단, 2=본부, 4=지점, 5=센터, 7=사원)
    private String employeeCode;           // 수금사원코드
    private String employeeName;           // 수금사원명

    // 전체 합계
    private Integer totalCount;
    private Long totalMonthlyPremium;
    private Long totalFirstPremium;
    private Long totalConverted;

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
    private Map<String, InsuranceMetrics> insuranceData;

    @Data
    public static class InsuranceMetrics {
        private Integer count;
        private Long monthlyPremium;
        private Long firstPremium;
        private Long converted;
    }
}
