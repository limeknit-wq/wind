package com.appdoggaebi.megaliferootback.domain.dto;

import lombok.Data;

@Data
public class DtoDeptRanking {

    private Integer rank;
    private String businessUnit;
    private String headquarters;
    private String branch;
    private String center;
    private String employeeCode;
    private String employeeName;

    // 생손보 장기업적 합계
    private Long totalPremium;
    private Long totalConverted;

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
