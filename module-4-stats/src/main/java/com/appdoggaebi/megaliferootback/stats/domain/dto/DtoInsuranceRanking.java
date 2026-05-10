package com.appdoggaebi.megaliferootback.stats.domain.dto;

import lombok.Data;

@Data
public class DtoInsuranceRanking {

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
}
