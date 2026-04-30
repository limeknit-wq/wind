package com.appdoggaebi.megaliferootback.domain.dto;

import lombok.Data;

@Data
public class DtoPerformanceOverview {

    private String businessUnit;
    private Integer headCountTotal;
    private Integer headCountActive;
    private Double activeRate;

    // 생보계
    private Integer lifeCount;
    private Long lifeMonthlyPremium;
    private Long lifeFirstPremium;
    private Long lifeMonthlyInsurance;

    // 생보 보종별
    private Long lifeWholeLife;
    private Long lifeProtection;
    private Long lifeCi;
    private Long lifeExecutive;
    private Long lifeTerm;
    private Long lifeAnnuity;
    private Long lifeAnnuitySavings;
    private Long lifeVariableWholeLife;
    private Long lifeVul;
    private Long lifeVa;

    // 손보 장기계
    private Integer nonLifeCount;
    private Long nonLifeMonthlyPremium;
    private Long nonLifeFirstPremium;
    private Long nonLifeMonthlyInsurance;

    // 손보 보종별
    private Long nonLifeProtection;
    private Long nonLifeAnnuity;
    private Long nonLifeProperty;
    private Long nonLifeSavings;

    // 자동차
    private Integer autoCount;
    private Long autoPremium;

    // 일반
    private Integer generalCount;
    private Long generalPremium;
}
