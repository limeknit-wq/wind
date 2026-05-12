package com.appdoggaebi.megaliferootback.stats.domain.dto;

import lombok.Data;

@Data
public class Dto2_PerformanceOverview {

    // 조직 계층
    private String businessUnitCode;       // ← 파라미터 storeCode 직접 설정 / 사원행: SyClosingEmployeeMaster.businessUnitCode (마감사원마스터.사업단코드)
    private String businessUnit;           // ← [enrichment] SyClosingEmployeeMaster.businessUnitName (마감사원마스터.사업단명)
    private String headquartersCode;       // ← [enrichment] SyClosingStoreMaster 트리의 depth=1 점포코드 / fallback: SyClosingEmployeeMaster.headquartersCode
    private String headquartersName;       // ← [enrichment] SyClosingStoreMaster.storeName (마감점포마스터.점포명) / fallback: SyClosingEmployeeMaster.headquartersName
    private String branchCode;             // ← [enrichment] SyClosingStoreMaster 트리의 depth=2 점포코드 / fallback: SyClosingEmployeeMaster.subBranchCode
    private String branchName;             // ← [enrichment] SyClosingStoreMaster.storeName (마감점포마스터.점포명) / fallback: SyClosingEmployeeMaster.subBranchName
    private String centerCode;             // ← [enrichment] SyClosingStoreMaster 트리의 depth=3 점포코드 / fallback: SyClosingEmployeeMaster.colUnnamed2
    private String centerName;             // ← [enrichment] SyClosingStoreMaster.storeName (마감점포마스터.점포명) / fallback: SyClosingEmployeeMaster.name
    private String storeCode;              // ← 조직행: 해당 조직의 점포코드 / 사원행: SyClosingEmployeeMaster.directStoreCode (마감사원마스터.직상점포코드)
    private Integer storeLevel;            // ← [계산] 조직 트리 depth (1=사업단, 2=본부, 4=지점, 5=센터, 99=사원)
    private String sortOrder;              // ← [미사용] 트리 정렬용 (현재 미설정)
    private Integer sortOrder4;            // ← [계산] 레벨 표시 (1=사업단, 2=본부, 3=지점, 4=센터, 10=사원)

    // 사원 정보 (storeLevel=99)
    private String employeeCode;           // ← CommissionDetailEmployee 그룹핑 키 (수금사원코드 우선)
    private String employeeName;           // ← [enrichment] SyClosingEmployeeMaster.employeeName + "[" + employeeCode + "]" (마감사원마스터.사원명)
    private String employmentStatus;       // ← [미사용] 재직구분 (현재 미설정)

    // 인원
    private Integer headCountTotal;        // ← [계산] allClosingMap에서 퇴직='N'/'F' AND 영업사원인 사원 수 (조직별 BFS 범위)
    private Integer headCountActive;       // ← [계산] empToContracts에서 계약 실적이 있는 사원 수 (가동인원)
    private Double activeRate;             // ← [계산] headCountActive / headCountTotal * 100 (소수점1자리)

    // 생보계
    private Integer lifeCount;             // ← [계산] ISR1xx 보험사코드 + contractType!=자동차/일반 인 ContractMaster 건수
    private Long lifeMonthlyPremium;       // ← [계산] 생보 sum(ContractMaster.originalPremium / 납입주기계수) — calcMonthlyNormalizedContract()
    private Long lifeFirstPremium;         // ← [계산] 생보 sum(ContractMaster.originalPremium) — 월초보험료
    private Long lifeMonthlyInsurance;     // ← [계산] lifeMonthlyPremium과 동일값 (월납보험료=월납화보험료)

    // 생보 보종별 — ContractMaster.insuranceTypeCode (계약마스터.보종코드) 기반 분류, sum(월납화보험료)
    private Long lifeWholeLife;            // ← [계산] insuranceTypeCode="생종" 월납화보험료 합계
    private Long lifeProtection;           // ← [계산] insuranceTypeCode="생보장" 월납화보험료 합계
    private Long lifeCi;                   // ← [계산] insuranceTypeCode="생CI" 월납화보험료 합계
    private Long lifeExecutive;            // ← [계산] insuranceTypeCode="생경정" 월납화보험료 합계
    private Long lifeTerm;                 // ← [계산] insuranceTypeCode="생정" 월납화보험료 합계
    private Long lifeAnnuity;              // ← [계산] insuranceTypeCode="생연" 월납화보험료 합계
    private Long lifeAnnuitySavings;       // ← [계산] insuranceTypeCode="생연저" 월납화보험료 합계
    private Long lifeVariableWholeLife;    // ← [계산] insuranceTypeCode="생변종" 월납화보험료 합계
    private Long lifeVul;                  // ← [계산] insuranceTypeCode="생VUL"/"생변종신" 월납화보험료 합계
    private Long lifeVa;                   // ← [계산] insuranceTypeCode="생변연"/"생VA" 월납화보험료 합계

    // 손보 장기계
    private Integer nonLifeCount;          // ← [계산] ISR2xx 보험사코드 + contractType!=자동차/일반 인 ContractMaster 건수
    private Long nonLifeMonthlyPremium;    // ← [계산] 손보 sum(ContractMaster.originalPremium / 납입주기계수)
    private Long nonLifeFirstPremium;      // ← [계산] 손보 sum(ContractMaster.originalPremium) — 월초보험료
    private Long nonLifeMonthlyInsurance;  // ← [계산] nonLifeMonthlyPremium과 동일값 (월납보험료=월납화보험료)

    // 손보 보종별 — ContractMaster.insuranceTypeCode (계약마스터.보종코드) 기반 분류, sum(월납화보험료)
    private Long nonLifeProtection;        // ← [계산] insuranceTypeCode="손보장" 월납화보험료 합계
    private Long nonLifeAnnuity;           // ← [계산] insuranceTypeCode="손연" 월납화보험료 합계
    private Long nonLifeProperty;          // ← [계산] insuranceTypeCode="손재" 월납화보험료 합계
    private Long nonLifeSavings;           // ← [계산] insuranceTypeCode="손저" 월납화보험료 합계

    // 자동차
    private Integer autoCount;             // ← [계산] contractType="자동차"인 ContractMaster 건수
    private Long autoPremium;              // ← [계산] 자동차 sum(ContractMaster.originalPremium)

    // 일반
    private Integer generalCount;          // ← [계산] contractType="일반"인 ContractMaster 건수
    private Long generalPremium;           // ← [계산] 일반 sum(ContractMaster.originalPremium)

    // 전월 비교 — 전월 ContractMaster 기반 동일 집계 (보험사코드 필터 시 전월 데이터 미표시)
    private Integer prevLifeCount;         // ← [계산] 전월 생보 ContractMaster 건수
    private Long prevLifeFirstPremium;     // ← [계산] 전월 생보 sum(originalPremium)
    private Integer prevNonLifeCount;      // ← [계산] 전월 손보 ContractMaster 건수
    private Long prevNonLifeFirstPremium;  // ← [계산] 전월 손보 sum(originalPremium)
    private Integer prevAutoCount;         // ← [계산] 전월 자동차 ContractMaster 건수
    private Long prevAutoPremium;          // ← [계산] 전월 자동차 sum(originalPremium)
    private Integer prevGeneralCount;      // ← [계산] 전월 일반 ContractMaster 건수
    private Long prevGeneralPremium;       // ← [계산] 전월 일반 sum(originalPremium)

    // 전월 가동
    private Integer prevHeadCountActive;   // ← [계산] 전월 prevEmpToContracts에서 계약 실적이 있는 사원 수
}
