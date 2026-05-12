package com.appdoggaebi.megaliferootback.stats.domain.dto;

import lombok.Data;

@Data
public class Dto2_PerformanceOverview {

    // SyClosingEmployeeMaster | SyClosingStoreMaster 기반 조직 계층
    private String businessUnitCode;
    private String businessUnit;           // 사업단 | SyClosingEmployeeMaster.businessUnitName
    private String headquartersCode;       // SyClosingStoreMaster.storeCode | SyClosingEmployeeMaster.headquartersCode
    private String headquartersName;       // 본부 | SyClosingStoreMaster.storeName | SyClosingEmployeeMaster.headquartersName
    private String branchCode;             // SyClosingStoreMaster.storeCode | SyClosingEmployeeMaster.subBranchCode
    private String branchName;             // 지점 | SyClosingStoreMaster.storeName | SyClosingEmployeeMaster.subBranchName
    private String centerCode;             // SyClosingStoreMaster.storeCode | SyClosingEmployeeMaster.colUnnamed2
    private String centerName;             // 센터(팀) | SyClosingStoreMaster.storeName | SyClosingEmployeeMaster.name
    private String storeCode;
    private Integer storeLevel;            // 트리 depth (1=사업단, 2=본부, 4=지점, 5=센터, 99=사원)
    private String sortOrder;
    private Integer sortOrder4;

    // 사원 정보 (storeLevel=99)
    private String employeeCode;
    private String employeeName;           // 사원 | SyClosingEmployeeMaster.employeeName + "[" + employeeCode + "]"
    private String employmentStatus;

    // 인원
    private Integer headCountTotal;        // count(재직 영업사원)
    private Integer headCountActive;       // count(실적있는 사원)
    private Double activeRate;             // headCountActive / headCountTotal * 100

    // 생보계 — sum(ContractMaster where ISR1xx, contractType!=자동차/일반)
    private Integer lifeCount;
    private Long lifeMonthlyPremium;       // sum(originalPremium / 납입주기계수)
    private Long lifeFirstPremium;         // sum(originalPremium)
    private Long lifeMonthlyInsurance;     // = lifeMonthlyPremium

    // 생보 보종별 — sum(월납화) by ContractMaster.insuranceTypeCode
    private Long lifeWholeLife;            // 생종
    private Long lifeProtection;           // 생보장
    private Long lifeCi;                   // 생CI
    private Long lifeExecutive;            // 생경정
    private Long lifeTerm;                 // 생정
    private Long lifeAnnuity;              // 생연
    private Long lifeAnnuitySavings;       // 생연저
    private Long lifeVariableWholeLife;    // 생변종
    private Long lifeVul;                  // 생VUL/생변종신
    private Long lifeVa;                   // 생변연/생VA

    // 손보 장기계 — sum(ContractMaster where ISR2xx, contractType!=자동차/일반)
    private Integer nonLifeCount;
    private Long nonLifeMonthlyPremium;    // sum(originalPremium / 납입주기계수)
    private Long nonLifeFirstPremium;      // sum(originalPremium)
    private Long nonLifeMonthlyInsurance;  // = nonLifeMonthlyPremium

    // 손보 보종별
    private Long nonLifeProtection;        // 손보장
    private Long nonLifeAnnuity;           // 손연
    private Long nonLifeProperty;          // 손재
    private Long nonLifeSavings;           // 손저

    // 자동차 — contractType="자동차"
    private Integer autoCount;
    private Long autoPremium;              // sum(originalPremium)

    // 일반 — contractType="일반"
    private Integer generalCount;
    private Long generalPremium;           // sum(originalPremium)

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
