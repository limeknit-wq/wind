package com.appdoggaebi.megaliferootback.stats.domain.dto;

import lombok.Data;

import java.util.Map;

@Data
public class Dto4_MonthlyPerformance {

    private String performanceMonth;       // ← [계산] generateMonthRange()로 생성된 YYYYMM 월도 문자열
    private String label;                  // ← [계산] performanceMonth → "YYYY-MM" 포맷 변환 (프론트 구분 컬럼용)

    // 전체 합계 — 월도별 ContractMaster→CDE 변환 후 집계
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

    // ISR별 데이터: key=ISR코드, value=InsuranceMetrics — CDE.partnerCompany별 GROUP BY 집계
    private Map<String, Dto3_InsuranceStatus.InsuranceMetrics> insuranceData; // ← [계산] Dto3_InsuranceStatus.InsuranceMetrics 재사용, ISR별 건수/월납화/월초/환산
}
