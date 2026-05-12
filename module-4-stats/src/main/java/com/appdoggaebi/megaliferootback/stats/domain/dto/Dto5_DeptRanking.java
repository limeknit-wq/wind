package com.appdoggaebi.megaliferootback.stats.domain.dto;

import lombok.Data;

@Data
public class Dto5_DeptRanking {

    private Integer rank;                  // totalCount 내림차순 순위 (AtomicInteger 자동 부여)
    private String businessUnitCode;       // SyClosingEmployeeMaster.businessUnitCode
    private String businessUnit;           // SyClosingEmployeeMaster.businessUnitName
    private String headquartersCode;       // SyClosingEmployeeMaster.headquartersCode
    private String headquarters;           // SyClosingEmployeeMaster.headquartersName
    private String branchCode;             // SyClosingEmployeeMaster.subBranchCode
    private String branch;                 // SyClosingEmployeeMaster.subBranchName
    private String center;                 // SyClosingEmployeeMaster.name
    private String employeeCode;           // CDE(ContractMaster→CommissionDetailEmployee 변환) 그룹핑 키 (수금사원코드 우선)
    private String employeeName;           // SyClosingEmployeeMaster.employeeName / fallback: Employee.employeeName

    // 전체 합계 — 사원별 CDE 집계
    private Integer totalCount;            // countDistinctPolicies(empDetails) — distinct(partnerCompany+policyNumber) 건수
    private Long totalMonthlyPremium;      // lifeMonthlyP + nlMonthlyP + autoMonthlyP + genMonthlyP
    private Long totalFirstPremium;        // lifeFirstP + nlFirstP + autoFirstP + genFirstP
    private Long totalPremium;             // totalFirstPremium과 동일값 복사
    private Long totalConverted;           // sum(CDE.convertedPremium) — 현재 CDE 변환 시 미설정(null→0)

    // 생보업적 — ISR1xx + contractType!=자동차/일반
    private Integer lifeCount;             // 생보 distinct policy 건수 (lifePolicies.size())
    private Long lifeMonthlyPremium;       // 생보 sum(calcMonthlyNormalized(CDE, contractMap))
    private Long lifeFirstPremium;         // 생보 sum(CDE.paidPremium)
    private Long lifeMonthlyInsurance;     // 생보 sum(CDE.paidPremium) — lifeFirstPremium과 동일값
    private Long lifeConverted;            // 생보 sum(CDE.convertedPremium)

    // 손보(장기)업적 — ISR2xx + contractType!=자동차/일반
    private Integer nonLifeCount;          // 손보 distinct policy 건수 (nlPolicies.size())
    private Long nonLifeMonthlyPremium;    // 손보 sum(calcMonthlyNormalized(CDE, contractMap))
    private Long nonLifeFirstPremium;      // 손보 sum(CDE.paidPremium)
    private Long nonLifeMonthlyInsurance;  // 손보 sum(CDE.paidPremium) — nonLifeFirstPremium과 동일값
    private Long nonLifeConverted;         // 손보 sum(CDE.convertedPremium)

    // 자동차 — productCategory가 "자동차" 포함
    private Integer autoCount;             // 자동차 distinct policy 건수 (autoPolicies.size())
    private Long autoMonthlyPremium;       // 자동차 sum(calcMonthlyNormalized(CDE, contractMap))
    private Long autoFirstPremium;         // 자동차 sum(CDE.paidPremium)

    // 일반 — productCategory가 "일반" 포함
    private Integer generalCount;          // 일반 distinct policy 건수 (genPolicies.size())
    private Long generalMonthlyPremium;    // 일반 sum(calcMonthlyNormalized(CDE, contractMap))
    private Long generalFirstPremium;      // 일반 sum(CDE.paidPremium)
}
