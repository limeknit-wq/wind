package com.appdoggaebi.megaliferootback.stats.domain.dto;

import lombok.Data;

/**
 * 1_보험사별실적순위 통합 DTO
 * - 메인: 보험사별 순위
 * - OrgRanking: 조직별 순위 (inner class)
 * - PersonRanking: 인별 순위 (inner class)
 */
@Data
public class Dto1_InsuranceRanking {

    private Integer rank;                    // ← [계산] 생보/손보 각각 firstPremium 내림차순 순위 (합계행은 0)
    private String insuranceCompanyCode;     // ← ContractMaster.insuranceCompanyCode (계약마스터.보험사코드) — GROUP BY 키 / 합계행: "LIFE_TOTAL"/"NONLIFE_TOTAL"
    private String insuranceCompanyName;     // ← [enrichment] INSURANCE_COMPANY_NAME_MAP.get(insuranceCompanyCode) — ISR코드→보험사명 변환 / 합계행: "생보합계"/"손보합계"
    private Integer contractCount;           // ← [계산] 당월 해당 보험사 ContractMaster 건수 (계약상태='C01')
    private Long monthlyPremium;             // ← [계산] 당월 sum(ContractMaster.originalPremium / 납입주기계수) — calcMonthlyNormalizedContract()
    private Long firstPremium;               // ← [계산] 당월 sum(ContractMaster.originalPremium) — 월초보험료(원보험료)
    private Double shareRate;                // ← [계산] firstPremium / 전체ISR합계firstPremium * 100 (소수점1자리 내림)
    private Long totalPremium;               // ← [계산] firstPremium과 동일값 복사

    // 전월 비교
    private Integer prevContractCount;       // ← [계산] 전월 해당 보험사 ContractMaster 건수 (계약상태 NOT IN 'C02','C04','C09','C11')
    private Long prevMonthlyPremium;         // ← [계산] 전월 sum(ContractMaster.originalPremium / 납입주기계수)
    private Long prevFirstPremium;           // ← [계산] 전월 sum(ContractMaster.originalPremium)
    private Integer countChange;             // ← [계산] contractCount - prevContractCount
    private Long monthlyPremiumChange;       // ← [계산] monthlyPremium - prevMonthlyPremium
    private Long firstPremiumChange;         // ← [계산] firstPremium - prevFirstPremium

    @Data
    public static class OrgRanking {
        private Integer rank;                // ← [계산] firstPremium 내림차순 순위
        private String orgName;              // ← [enrichment] SyClosingEmployeeMaster.businessUnitName (마감사원마스터.사업단명) / fallback: StoreMaster.storeName
        private Integer contractCount;       // ← [계산] 해당 조직 소속 사원의 ContractMaster 건수 합계
        private Long monthlyPremium;         // ← [계산] 해당 조직 sum(ContractMaster.originalPremium / 납입주기계수)
        private Long firstPremium;           // ← [계산] 해당 조직 sum(ContractMaster.originalPremium)
        private Double shareRate;            // ← [계산] firstPremium / 해당보험사유형 전체firstPremium * 100
    }

    @Data
    public static class PersonRanking {
        private Integer rank;                // ← [계산] firstPremium 내림차순 순위
        private String employeeName;         // ← [enrichment] SyClosingEmployeeMaster.employeeName (마감사원마스터.사원명) / fallback: Employee.employeeName
        private String employeeCode;         // ← ContractMaster.collectionEmployeeCode (계약마스터.수금사원코드) — GROUP BY 키
        private Integer contractCount;       // ← [계산] 해당 사원의 ContractMaster 건수
        private Long monthlyPremium;         // ← [계산] 해당 사원 sum(ContractMaster.originalPremium / 납입주기계수)
        private Long firstPremium;           // ← [계산] 해당 사원 sum(ContractMaster.originalPremium)
        private Double shareRate;            // ← [계산] firstPremium / 해당보험사유형 전체firstPremium * 100
    }
}
