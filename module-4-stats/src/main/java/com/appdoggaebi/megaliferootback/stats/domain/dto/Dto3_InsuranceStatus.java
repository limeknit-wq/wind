package com.appdoggaebi.megaliferootback.stats.domain.dto;

import lombok.Data;

import java.util.Map;

@Data
public class Dto3_InsuranceStatus {

    // SyClosingEmployeeMaster 기반 조직 계층
    private String businessUnitCode;
    private String businessUnit;           // 사업단 | SyClosingEmployeeMaster.businessUnitName
    private String headquartersCode;       // SyClosingEmployeeMaster.headquartersCode
    private String headquartersName;       // 본부 | SyClosingEmployeeMaster.headquartersName
    private String branchCode;             // SyClosingEmployeeMaster.subBranchCode
    private String branchName;             // 지점 | SyClosingEmployeeMaster.subBranchName
    private String centerCode;             // SyClosingEmployeeMaster.colUnnamed2
    private String centerName;             // 센터(팀) | SyClosingEmployeeMaster.name
    private String storeCode;              // SyClosingEmployeeMaster.directStoreCode
    private Integer storeLevel;            // 조직 트리 depth (1=사업단, 2=본부, 4=지점, 5=센터, 7=사원)
    private String employeeCode;           // 사원코드
    private String employeeName;           // 사원명 | SyClosingEmployeeMaster.employeeName

    // 전체 합계 — CDE(ContractMaster→CommissionDetailEmployee 변환) 기반 집계
    private Integer totalCount;            // countDistinctPolicies(details) — distinct(partnerCompany+policyNumber) 건수
    private Long totalMonthlyPremium;      // sum(calcMonthlyNormalized(CDE, contractMap)) — CDE.paidPremium / ContractMaster.paymentCycle 계수
    private Long totalFirstPremium;        // sum(CDE.paidPremium) — ContractMaster.firstPremium (계약마스터.초회보험료)에서 변환
    private Long totalConverted;           // sum(CDE.convertedPremium) — 현재 CDE 변환 시 미설정(null→0)

    // 생보 합계
    private Integer lifeCount;             // ISR1xx 필터 후 countDistinctPolicies()
    private Long lifeMonthlyPremium;       // ISR1xx 필터 후 sum(calcMonthlyNormalized())
    private Long lifeFirstPremium;         // ISR1xx 필터 후 sum(CDE.paidPremium)
    private Long lifeConverted;            // ISR1xx 필터 후 sum(CDE.convertedPremium)

    // 손보 합계
    private Integer nonLifeCount;          // ISR2xx 필터 후 countDistinctPolicies()
    private Long nonLifeMonthlyPremium;    // ISR2xx 필터 후 sum(calcMonthlyNormalized())
    private Long nonLifeFirstPremium;      // ISR2xx 필터 후 sum(CDE.paidPremium)
    private Long nonLifeConverted;         // ISR2xx 필터 후 sum(CDE.convertedPremium)

    // ISR별 데이터: key=ISR코드, value=InsuranceMetrics — partnerCompany별 GROUP BY 집계
    private Map<String, InsuranceMetrics> insuranceData; // CDE.partnerCompany별 그룹핑 → InsuranceMetrics 집계

    @Data
    public static class InsuranceMetrics {
        private Integer count;             // 해당 ISR의 countDistinctPolicies()
        private Long monthlyPremium;       // 해당 ISR의 sum(calcMonthlyNormalized())
        private Long firstPremium;         // 해당 ISR의 sum(CDE.paidPremium)
        private Long converted;            // 해당 ISR의 sum(CDE.convertedPremium)
    }
}
