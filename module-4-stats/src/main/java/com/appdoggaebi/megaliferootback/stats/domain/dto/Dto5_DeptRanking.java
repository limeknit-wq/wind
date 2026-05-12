package com.appdoggaebi.megaliferootback.stats.domain.dto;

import lombok.Data;

@Data
public class Dto5_DeptRanking {

    private Integer rank;
    private String businessUnitCode;
    private String businessUnit;
    private String headquartersCode;
    private String headquarters;
    private String branchCode;
    private String branch;
    private String center;
    private String employeeCode;
    private String employeeName;

    // 전체 합계
    private Integer totalCount;
    private Long totalMonthlyPremium;   // 총월납화보험료
    private Long totalFirstPremium;     // 총초회보험료
    private Long totalPremium;          // 총보험료
    private Long totalConverted;        // 총환산

    // 생보업적
    private Integer lifeCount;
    private Long lifeMonthlyPremium;
    private Long lifeFirstPremium;
    private Long lifeMonthlyInsurance;
    private Long lifeConverted;

    // 손보(장기)업적
    private Integer nonLifeCount;
    private Long nonLifeMonthlyPremium;
    private Long nonLifeFirstPremium;
    private Long nonLifeMonthlyInsurance;
    private Long nonLifeConverted;

    // 자동차
    private Integer autoCount;
    private Long autoMonthlyPremium;
    private Long autoFirstPremium;

    // 일반
    private Integer generalCount;
    private Long generalMonthlyPremium;
    private Long generalFirstPremium;
}
