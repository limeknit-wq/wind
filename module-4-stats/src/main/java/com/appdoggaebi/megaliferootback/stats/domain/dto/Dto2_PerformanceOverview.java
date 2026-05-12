package com.appdoggaebi.megaliferootback.stats.domain.dto;

import lombok.Data;

@Data
public class Dto2_PerformanceOverview {

    // 조직 계층
    private String businessUnitCode;
    private String businessUnit;           // 사업단명
    private String headquartersCode;
    private String headquartersName;       // 본부명
    private String branchCode;
    private String branchName;             // 지점명
    private String centerCode;
    private String centerName;             // 센터명
    private String storeCode;              // 점포코드
    private Integer storeLevel;            // 점포레벨 (1=사업단, 2=본부, 4=지점, 5=센터, 99=사원)
    private String sortOrder;              // 순서 (트리 정렬용)
    private Integer sortOrder4;            // 순서4 (레벨 표시)

    // 사원 정보 (storeLevel=99)
    private String employeeCode;
    private String employeeName;
    private String employmentStatus;       // 재직구분

    // 인원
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

    // 전월 비교
    private Integer prevLifeCount;
    private Long prevLifeFirstPremium;
    private Integer prevNonLifeCount;
    private Long prevNonLifeFirstPremium;
    private Integer prevAutoCount;
    private Long prevAutoPremium;
    private Integer prevGeneralCount;
    private Long prevGeneralPremium;

    // 전월 가동
    private Integer prevHeadCountActive;
}
