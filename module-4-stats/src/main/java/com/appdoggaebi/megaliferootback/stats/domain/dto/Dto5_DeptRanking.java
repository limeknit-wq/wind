package com.appdoggaebi.megaliferootback.stats.domain.dto;

import lombok.Data;

@Data
public class Dto5_DeptRanking {

    private Integer rank;                  // ← [계산] totalCount 내림차순 순위 (AtomicInteger 자동 부여)
    private String businessUnitCode;       // ← [enrichment] SyClosingEmployeeMaster.businessUnitCode (마감사원마스터.사업단코드)
    private String businessUnit;           // ← [enrichment] SyClosingEmployeeMaster.businessUnitName (마감사원마스터.사업단명)
    private String headquartersCode;       // ← [enrichment] SyClosingEmployeeMaster.headquartersCode (마감사원마스터.본부코드)
    private String headquarters;           // ← [enrichment] SyClosingEmployeeMaster.headquartersName (마감사원마스터.본부명)
    private String branchCode;             // ← [enrichment] SyClosingEmployeeMaster.subBranchCode (마감사원마스터.지점코드)
    private String branch;                 // ← [enrichment] SyClosingEmployeeMaster.subBranchName (마감사원마스터.지점명)
    private String center;                 // ← [enrichment] SyClosingEmployeeMaster.name (마감사원마스터.센터명)
    private String employeeCode;           // ← CDE(ContractMaster→CommissionDetailEmployee 변환) 그룹핑 키 (수금사원코드 우선)
    private String employeeName;           // ← [enrichment] SyClosingEmployeeMaster.employeeName (마감사원마스터.사원명) / fallback: Employee.employeeName (사원마스터.사원명)

    // 전체 합계 — 사원별 CDE 집계
    private Integer totalCount;            // ← [계산] countDistinctPolicies(empDetails) — distinct(partnerCompany+policyNumber) 건수
    private Long totalMonthlyPremium;      // ← [계산] lifeMonthlyP + nlMonthlyP + autoMonthlyP + genMonthlyP
    private Long totalFirstPremium;        // ← [계산] lifeFirstP + nlFirstP + autoFirstP + genFirstP
    private Long totalPremium;             // ← [계산] totalFirstPremium과 동일값 복사
    private Long totalConverted;           // ← [계산] sum(CDE.convertedPremium) — 현재 CDE 변환 시 미설정(null→0)

    // 생보업적 — ISR1xx + contractType!=자동차/일반
    private Integer lifeCount;             // ← [계산] 생보 distinct policy 건수 (lifePolicies.size())
    private Long lifeMonthlyPremium;       // ← [계산] 생보 sum(calcMonthlyNormalized(CDE, contractMap))
    private Long lifeFirstPremium;         // ← [계산] 생보 sum(CDE.paidPremium)
    private Long lifeMonthlyInsurance;     // ← [계산] 생보 sum(CDE.paidPremium) — lifeFirstPremium과 동일값
    private Long lifeConverted;            // ← [계산] 생보 sum(CDE.convertedPremium)

    // 손보(장기)업적 — ISR2xx + contractType!=자동차/일반
    private Integer nonLifeCount;          // ← [계산] 손보 distinct policy 건수 (nlPolicies.size())
    private Long nonLifeMonthlyPremium;    // ← [계산] 손보 sum(calcMonthlyNormalized(CDE, contractMap))
    private Long nonLifeFirstPremium;      // ← [계산] 손보 sum(CDE.paidPremium)
    private Long nonLifeMonthlyInsurance;  // ← [계산] 손보 sum(CDE.paidPremium) — nonLifeFirstPremium과 동일값
    private Long nonLifeConverted;         // ← [계산] 손보 sum(CDE.convertedPremium)

    // 자동차 — productCategory가 "자동차" 포함
    private Integer autoCount;             // ← [계산] 자동차 distinct policy 건수 (autoPolicies.size())
    private Long autoMonthlyPremium;       // ← [계산] 자동차 sum(calcMonthlyNormalized(CDE, contractMap))
    private Long autoFirstPremium;         // ← [계산] 자동차 sum(CDE.paidPremium)

    // 일반 — productCategory가 "일반" 포함
    private Integer generalCount;          // ← [계산] 일반 distinct policy 건수 (genPolicies.size())
    private Long generalMonthlyPremium;    // ← [계산] 일반 sum(calcMonthlyNormalized(CDE, contractMap))
    private Long generalFirstPremium;      // ← [계산] 일반 sum(CDE.paidPremium)
}
