package com.appdoggaebi.megaliferootback.stats.domain.dto;

import lombok.Data;

/**
 * 1_보험사별실적순위 통합 DTO
 * - 메인: 보험사별 순위
 * - OrgRanking: 조직별 순위 (inner class)
 * - PersonRanking: 인별 순위 (inner class)
 */
@Data
public class Dto1_InsuranceRanking {

    private Integer rank;
    private String insuranceCompanyCode;
    private String insuranceCompanyName;
    private Integer contractCount;
    private Long monthlyPremium;
    private Long firstPremium;
    private Double shareRate;
    private Long totalPremium;

    // 전월 비교
    private Integer prevContractCount;
    private Long prevMonthlyPremium;
    private Long prevFirstPremium;
    private Integer countChange;
    private Long monthlyPremiumChange;
    private Long firstPremiumChange;

    @Data
    public static class OrgRanking {
        private Integer rank;
        private String orgName;
        private Integer contractCount;
        private Long monthlyPremium;
        private Long firstPremium;
        private Double shareRate;
    }

    @Data
    public static class PersonRanking {
        private Integer rank;
        private String employeeName;
        private String employeeCode;
        private Integer contractCount;
        private Long monthlyPremium;
        private Long firstPremium;
        private Double shareRate;
    }
}
