package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterCollectionTransferHistory;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto3_CollectionTransfer {

    // 이관이력 필드
    private String insuranceCompanyCode;               // ← ContractMasterCollectionTransferHistory.insuranceCompanyCode (계약마스터_수금이관이력.보험사코드)
    private String policyNumber;                       // ← ContractMasterCollectionTransferHistory.policyNumber (계약마스터_수금이관이력.증권번호)
    private Integer serialNumber;                      // ← ContractMasterCollectionTransferHistory.serialNumber (계약마스터_수금이관이력.일련번호)
    private String transferType;                       // ← ContractMasterCollectionTransferHistory.Category (계약마스터_수금이관이력.이관구분)
    private String previousCollectionEmployeeCode;     // ← ContractMasterCollectionTransferHistory.CollectionEmployeeCode (계약마스터_수금이관이력.이전수금사원코드)
    private String currentCollectionEmployeeCode;      // ← ContractMasterCollectionTransferHistory.CollectionEmployeeCode2 (계약마스터_수금이관이력.최종수금사원코드)
    private String transferDate;                       // ← ContractMasterCollectionTransferHistory.DateValue (계약마스터_수금이관이력.이관일자)
    private String transferReason;                     // ← ContractMasterCollectionTransferHistory.colUnnamed (계약마스터_수금이관이력.이관사유)
    private String registerEmployeeCode;               // ← ContractMasterCollectionTransferHistory.registerEmployeeCode (계약마스터_수금이관이력.등록사원코드)
    private LocalDateTime registerDate;                // ← ContractMasterCollectionTransferHistory.registerDate (계약마스터_수금이관이력.등록일자)

    // enrichment - 사원명
    private String previousCollectionEmployeeName;     // ← [enrichment] Employee.employeeName lookup by previousCollectionEmployeeCode
    private String currentCollectionEmployeeName;      // ← [enrichment] Employee.employeeName lookup by currentCollectionEmployeeCode
    private String recruitEmployeeName;                // ← [enrichment] Employee.employeeName lookup by recruitEmployeeCode

    // enrichment - 계약정보 (ContractMaster JOIN)
    private String insuranceCompanyName;               // ← [enrichment] 보험사명 캐시 lookup by insuranceCompanyCode
    private String productName;                        // ← [enrichment] ContractMaster.productName (계약마스터.상품명)
    private Long originalPremium;                      // ← [enrichment] ContractMaster.originalPremium (계약마스터.원보험료)
    private Long monthlyConvertedPremium;              // ← [enrichment] ContractMaster.monthlyConvertedPremium (계약마스터.월납환산P)
    private String paymentCycle;                       // ← [enrichment] ContractMaster.paymentCycle (계약마스터.납입주기)
    private String contractDate;                       // ← [enrichment] ContractMaster.contractDate (계약마스터.계약일자)
    private String maturityDate;                       // ← [enrichment] ContractMaster.maturityDate (계약마스터.만기일자)
    private String contractStatus;                     // ← [enrichment] ContractMaster.contractStatus (계약마스터.계약상태)
    private String contractStatusName;                 // ← [enrichment] CommonCode 코드→명칭 변환 (계약상태 코드명)
    private String Status;                             // ← [enrichment] ContractMaster.Status (계약마스터.수금상태)
    private String contractorName;                     // ← [enrichment] ContractMaster.contractorName (계약마스터.계약자명)
    private String insuredName;                        // ← [enrichment] ContractMaster.insuredName (계약마스터.주피보험자명)
    private String lastPaymentDate;                    // ← [enrichment] ContractMaster.lastPaymentDate (계약마스터.최종납입일)
    private String lastPaymentMonth;                   // ← [enrichment] ContractMaster.lastPaymentMonth (계약마스터.최종납입월도)
    private String recruitEmployeeCode;                // ← [enrichment] ContractMaster.recruitEmployeeCode (계약마스터.모집사원코드)

    // enrichment - 조직
    private String collectionBusinessUnitName;         // ← [enrichment] 현재수금사원 조직계층 사업단명
    private String collectionHeadquartersName;         // ← [enrichment] 현재수금사원 조직계층 본부명
    private String previousBusinessUnitName;           // ← [enrichment] 이전수금사원 조직계층 사업단명
    private String previousHeadquartersName;           // ← [enrichment] 이전수금사원 조직계층 본부명

    public Dto3_CollectionTransfer(ContractMasterCollectionTransferHistory entity) {
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.policyNumber = entity.getPolicyNumber();
        this.serialNumber = entity.getSerialNumber();
        this.transferType = entity.getCategory();
        this.previousCollectionEmployeeCode = entity.getCollectionEmployeeCode();
        this.currentCollectionEmployeeCode = entity.getCollectionEmployeeCode2();
        this.transferDate = entity.getDateValue();
        this.transferReason = entity.getColUnnamed();
        this.registerEmployeeCode = entity.getRegisterEmployeeCode();
        this.registerDate = entity.getRegisterDate();
    }
}
