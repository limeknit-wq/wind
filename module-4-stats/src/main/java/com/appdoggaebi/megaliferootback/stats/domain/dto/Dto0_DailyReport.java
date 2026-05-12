package com.appdoggaebi.megaliferootback.stats.domain.dto;

import lombok.Data;

/**
 * 0_영업일보 통합 DTO (인별/조직 공용)
 * - 인별: employeeCode/employeeName 사용, storeLevel/storeCode/headCount 미사용
 * - 조직: storeLevel/storeCode/storeName/headCount 사용
 */
@Data
public class Dto0_DailyReport {

    // 조직 계층
    private String businessUnit;      // SyClosingEmployeeMaster.businessUnitName / fallback: StoreMaster 트리 탐색
    private String headquarters;      // SyClosingEmployeeMaster.headquartersName / fallback: StoreMaster 트리 탐색
    private String branch;            // SyClosingEmployeeMaster.subBranchName / fallback: StoreMaster 트리 탐색
    private String center;            // SyClosingEmployeeMaster.name / fallback: StoreMaster 트리 탐색
    private String team;              // SyClosingEmployeeMaster.teamName / fallback: StoreMaster 트리 탐색
    private Integer headCount;        // 조직행: 하위 사원 수 (personData.size()) / FC행: 1

    // 계층 레벨 (1=사업단합계, 2=본부, 3=지점, 4=센터, 5=팀, 10=FC사원)
    private Integer storeLevel;       // 조직 트리 빌드 시 depth에 따라 할당 (1/2/3/4/10)
    private String storeCode;         // (미사용)
    private String storeName;         // 조직행: 해당 조직명 / FC행: employeeName 복사

    // FC 사원 정보
    private String employeeCode;      // ContractMaster 그룹핑 키 (수금사원코드 우선, 조직 외이면 모집사원코드)
    private String employeeName;      // SyClosingEmployeeMaster.employeeName / fallback: Employee.employeeName

    // 전체
    private Integer totalCount;       // 사원 귀속 ContractMaster 건수 합계
    private Long totalMonthlyPremium; // sum(ContractMaster.originalPremium / 납입주기계수) — calcMonthlyNormalizedContract()
    private Long totalPremium;        // sum(ContractMaster.originalPremium) — 월초보험료(초회보험료)
    private Long totalConverted;      // 현재 고정값 0 (본사DATA=0, 사업단DATA=미구현)
    private Long totalAdjusted;       // 현재 고정값 0 (조정환산보험료, 미구현)

    // 보장
    private Integer protectionCount;       // ContractMaster.productGroup이 "보장" 포함하는 건수
    private Long protectionMonthlyPremium; // 보장성 계약의 sum(originalPremium / 납입주기계수)
    private Long protectionPremium;        // 보장성 계약의 sum(originalPremium)

    // 저축
    private Integer savingsCount;          // ContractMaster.productGroup이 "저축" 또는 "변액" 포함하는 건수
    private Long savingsMonthlyPremium;    // 저축성 계약의 sum(originalPremium / 납입주기계수)
    private Long savingsPremium;           // 저축성 계약의 sum(originalPremium)

    // 장기
    private Integer longTermCount;         // contractType이 자동차/일반이 아닌 계약 건수
    private Long longTermMonthlyPremium;   // 장기 계약의 sum(originalPremium / 납입주기계수)
    private Long longTermPremium;          // 장기 계약의 sum(originalPremium)

    // 일반
    private Integer generalCount;          // contractType="일반" 또는 "자동차"인 계약 건수
    private Long generalMonthlyPremium;    // 일반/자동차 계약의 sum(originalPremium / 납입주기계수)
    private Long generalPremium;           // 일반/자동차 계약의 sum(originalPremium)

    // 기타
    private Integer etcCount;              // 보장/저축/장기/일반/자동차 어디에도 해당하지 않는 건수 (실질적으로 0)
    private Long etcMonthlyPremium;        // 기타 계약의 sum(originalPremium / 납입주기계수)
    private Long etcPremium;               // 기타 계약의 sum(originalPremium)

    /**
     * 영업일보 증권별 상세 (inner class)
     */
    @Data
    public static class Detail {
        private String policyNo;           // CommissionDetailEmployee.policyNumber
        private String collectorName;      // Employee.employeeName — collectionEmployeeCode로 조회, 없으면 employeeCode로 조회
        private String insurerName;        // INSURANCE_COMPANY_NAME_MAP.get(CommissionDetailEmployee.partnerCompany) — ISR코드→보험사명 변환
        private String productName;        // CommissionDetailEmployee.productName
        private String productType;        // CommissionDetailEmployee.productInsuranceType
        private Long monthlyPremium;       // CommissionDetailEmployee.settlementMonthPremium — 항상 0
        private Long paidPremium;          // CommissionDetailEmployee.paidPremium
        private Long convertedPremium;     // CommissionDetailEmployee.convertedPremium
        private Long adjustedConverted;    // convertedPremium * ContractMaster.adjustmentRate
        private String paymentMethod;      // CommissionDetailEmployee.paymentMethod
        private String contractDate;       // CommissionDetailEmployee.contractDate
        private String expiryDate;         // ContractMaster.maturityDate — policyNumber로 조회
        private String contractStatus;     // CommissionDetailEmployee.contractStatus
        private String contractor;         // CommissionDetailEmployee.contractor
        private String division;           // SyClosingEmployeeMaster.businessUnitName / fallback: Employee.businessUnitCode
        private String headquarters;       // SyClosingEmployeeMaster.headquartersName / fallback: Employee.headquartersCode
    }
}
