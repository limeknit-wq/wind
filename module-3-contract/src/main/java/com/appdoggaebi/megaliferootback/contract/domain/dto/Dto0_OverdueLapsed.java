package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import lombok.Data;

@Data
public class Dto0_OverdueLapsed {

    private String insuranceCompanyCode;       // ← ContractMaster.insuranceCompanyCode (계약마스터.보험사코드)
    private String policyNumber;               // ← ContractMaster.policyNumber (계약마스터.증권번호)
    private String contractDate;               // ← ContractMaster.contractDate (계약마스터.계약일자)
    private String contractStatus;             // ← ContractMaster.contractStatus (계약마스터.계약상태)
    private String Status;                     // ← ContractMaster.Status (계약마스터.수금상태)
    private String recruitEmployeeCode;        // ← ContractMaster.recruitEmployeeCode (계약마스터.모집사원코드)
    private String collectionEmployeeCode;     // ← ContractMaster.collectionEmployeeCode (계약마스터.수금사원코드)
    private String productName;                // ← ContractMaster.productName (계약마스터.상품명)
    private String contractorName;             // ← ContractMaster.contractorName (계약마스터.계약자명)
    private String insuredName;                // ← ContractMaster.insuredName (계약마스터.주피보험자명)
    private Long originalPremium;              // ← ContractMaster.originalPremium (계약마스터.원보험료)
    private Long lastPaymentInstallment;       // ← ContractMaster.lastPaymentInstallment (계약마스터.최종납입회차)
    private String lastPaymentDate;            // ← ContractMaster.lastPaymentDate (계약마스터.최종납입일)
    private String lastPaymentMonth;           // ← ContractMaster.lastPaymentMonth (계약마스터.최종납입월도)
    private String paymentCycle;               // ← ContractMaster.paymentCycle (계약마스터.납입주기)
    private String paymentDueName;             // ← ContractMaster.paymentDueName (계약마스터.납기명)
    private String insurancePeriod;            // ← ContractMaster.insurancePeriod (계약마스터.보험기간)
    private String maturityDate;               // ← ContractMaster.maturityDate (계약마스터.만기일자)
    private String contractType;               // ← ContractMaster.contractType (계약마스터.계약구분) — DEBUG
    private String insuranceTypeCode;          // ← ContractMaster.insuranceTypeCode (계약마스터.보종코드) — DEBUG
    private String contractDetailStatus;       // ← ContractMaster.contractDetailStatus (계약마스터.계약상세상태) — DEBUG
    private String contractStatusInsurer;      // ← ContractMaster.contractStatusInsurer (계약마스터.계약상태_원수사) — DEBUG

    // enrichment
    private String insuranceCompanyName;       // ← [enrichment] 보험사명 캐시 lookup by insuranceCompanyCode
    private String recruitEmployeeName;        // ← [enrichment] Employee.employeeName lookup by recruitEmployeeCode (사원마스터.사원명)
    private String collectionEmployeeName;     // ← [enrichment] Employee.employeeName lookup by collectionEmployeeCode (사원마스터.사원명)
    private String contractStatusName;         // ← [enrichment] CommonCode 코드→명칭 변환 (계약상태 코드명)
    private String collectionStatus;           // ← [계산] computeCollectionStatus() — 수납상태 (연체/실효예정/실효 등)
    private String collectionDirectStoreCode;  // ← [enrichment] Employee.directStore lookup by collectionEmployeeCode (사원마스터.직상점포)
    private String businessUnitName;           // ← [enrichment] 수금사원 조직계층 사업단명
    private String headquartersName;           // ← [enrichment] 수금사원 조직계층 본부명
    private String subBranchName;              // ← [enrichment] 수금사원 조직계층 지점명
    private String centerName;                 // ← [enrichment] 수금사원 조직계층 센터명
    private String teamName;                   // ← [enrichment] 수금사원 조직계층 팀명

    public Dto0_OverdueLapsed(ContractMaster entity) {
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.policyNumber = entity.getPolicyNumber();
        this.contractDate = entity.getContractDate();
        this.contractStatus = entity.getContractStatus();
        this.Status = entity.getStatus();
        this.recruitEmployeeCode = entity.getRecruitEmployeeCode();
        this.collectionEmployeeCode = entity.getCollectionEmployeeCode();
        this.productName = entity.getProductName();
        this.contractorName = entity.getContractorName();
        this.insuredName = entity.getInsuredName();
        this.originalPremium = entity.getOriginalPremium();
        this.lastPaymentInstallment = entity.getLastPaymentInstallment();
        this.lastPaymentDate = entity.getLastPaymentDate();
        this.lastPaymentMonth = entity.getLastPaymentMonth();
        this.paymentCycle = entity.getPaymentCycle();
        this.paymentDueName = entity.getPaymentDueName();
        this.insurancePeriod = entity.getInsurancePeriod();
        this.maturityDate = entity.getMaturityDate();
        this.contractType = entity.getContractType();
        this.insuranceTypeCode = entity.getInsuranceTypeCode();
        this.contractDetailStatus = entity.getContractDetailStatus();
        this.contractStatusInsurer = entity.getContractStatusInsurer();
    }
}
