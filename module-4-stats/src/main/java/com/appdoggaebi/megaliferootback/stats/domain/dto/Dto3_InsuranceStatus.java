package com.appdoggaebi.megaliferootback.stats.domain.dto;

import lombok.Data;

import java.util.Map;

@Data
public class Dto3_InsuranceStatus {

    // 조직 계층 — buildInsuranceStatusTree()에서 SyClosingEmployeeMaster 기반 설정
    private String businessUnitCode;       // ← 파라미터 storeCode 직접 설정
    private String businessUnit;           // ← [enrichment] allClosingMap에서 storeCode 매칭 → SyClosingEmployeeMaster.businessUnitName (마감사원마스터.사업단명)
    private String headquartersCode;       // ← [enrichment] SyClosingEmployeeMaster.headquartersCode (마감사원마스터.본부코드) — GROUP BY 키
    private String headquartersName;       // ← [enrichment] SyClosingEmployeeMaster.headquartersName (마감사원마스터.본부명)
    private String branchCode;             // ← [enrichment] SyClosingEmployeeMaster.subBranchCode (마감사원마스터.지점코드) — GROUP BY 키
    private String branchName;             // ← [enrichment] SyClosingEmployeeMaster.subBranchName (마감사원마스터.지점명)
    private String centerCode;             // ← [enrichment] SyClosingEmployeeMaster.colUnnamed2 (마감사원마스터.센터코드) — GROUP BY 키
    private String centerName;             // ← [enrichment] SyClosingEmployeeMaster.name (마감사원마스터.센터명)
    private String storeCode;              // ← buildInsuranceStatusRow()에서 level별 점포코드 / 사원행: SyClosingEmployeeMaster.directStoreCode
    private Integer storeLevel;            // ← [계산] 조직 트리 depth (1=사업단, 2=본부, 4=지점, 5=센터, 7=사원)
    private String employeeCode;           // ← 사원행(level=7): CommissionDetailEmployee 그룹핑 키 (수금사원코드)
    private String employeeName;           // ← [enrichment] SyClosingEmployeeMaster.employeeName (마감사원마스터.사원명)

    // 전체 합계 — CDE(ContractMaster→CommissionDetailEmployee 변환) 기반 집계
    private Integer totalCount;            // ← [계산] countDistinctPolicies(details) — distinct(partnerCompany+policyNumber) 건수
    private Long totalMonthlyPremium;      // ← [계산] sum(calcMonthlyNormalized(CDE, contractMap)) — CDE.paidPremium / ContractMaster.paymentCycle 계수
    private Long totalFirstPremium;        // ← [계산] sum(CDE.paidPremium) — ContractMaster.firstPremium (계약마스터.초회보험료)에서 변환
    private Long totalConverted;           // ← [계산] sum(CDE.convertedPremium) — 현재 CDE 변환 시 미설정(null→0)

    // 생보 합계
    private Integer lifeCount;             // ← [계산] ISR1xx 필터 후 countDistinctPolicies()
    private Long lifeMonthlyPremium;       // ← [계산] ISR1xx 필터 후 sum(calcMonthlyNormalized())
    private Long lifeFirstPremium;         // ← [계산] ISR1xx 필터 후 sum(CDE.paidPremium)
    private Long lifeConverted;            // ← [계산] ISR1xx 필터 후 sum(CDE.convertedPremium)

    // 손보 합계
    private Integer nonLifeCount;          // ← [계산] ISR2xx 필터 후 countDistinctPolicies()
    private Long nonLifeMonthlyPremium;    // ← [계산] ISR2xx 필터 후 sum(calcMonthlyNormalized())
    private Long nonLifeFirstPremium;      // ← [계산] ISR2xx 필터 후 sum(CDE.paidPremium)
    private Long nonLifeConverted;         // ← [계산] ISR2xx 필터 후 sum(CDE.convertedPremium)

    // ISR별 데이터: key=ISR코드, value=InsuranceMetrics — partnerCompany별 GROUP BY 집계
    private Map<String, InsuranceMetrics> insuranceData; // ← [계산] CDE.partnerCompany별 그룹핑 → InsuranceMetrics 집계

    @Data
    public static class InsuranceMetrics {
        private Integer count;             // ← [계산] 해당 ISR의 countDistinctPolicies()
        private Long monthlyPremium;       // ← [계산] 해당 ISR의 sum(calcMonthlyNormalized())
        private Long firstPremium;         // ← [계산] 해당 ISR의 sum(CDE.paidPremium)
        private Long converted;            // ← [계산] 해당 ISR의 sum(CDE.convertedPremium)
    }
}
