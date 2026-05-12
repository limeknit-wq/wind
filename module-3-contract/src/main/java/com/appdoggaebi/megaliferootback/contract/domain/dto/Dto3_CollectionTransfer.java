package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterCollectionTransferHistory;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto3_CollectionTransfer {

    // 이관이력 필드
    private String insuranceCompanyCode;               // ContractMasterCollectionTransferHistory.insuranceCompanyCode (계약마스터_수금이관이력.보험사코드)
    private String policyNumber;                       // ContractMasterCollectionTransferHistory.policyNumber (계약마스터_수금이관이력.증권번호)
    private Integer serialNumber;                      // ContractMasterCollectionTransferHistory.serialNumber (계약마스터_수금이관이력.일련번호)
    private String transferType;                       // ContractMasterCollectionTransferHistory.Category (계약마스터_수금이관이력.이관구분)
    private String previousCollectionEmployeeCode;     // ContractMasterCollectionTransferHistory.CollectionEmployeeCode (계약마스터_수금이관이력.이전수금사원코드)
    private String currentCollectionEmployeeCode;      // ContractMasterCollectionTransferHistory.CollectionEmployeeCode2 (계약마스터_수금이관이력.최종수금사원코드)
    private String transferDate;                       // ContractMasterCollectionTransferHistory.DateValue (계약마스터_수금이관이력.이관일자)
    private String transferReason;                     // ContractMasterCollectionTransferHistory.colUnnamed (계약마스터_수금이관이력.이관사유)
    private String registerEmployeeCode;               // ContractMasterCollectionTransferHistory.registerEmployeeCode (계약마스터_수금이관이력.등록사원코드)
    private LocalDateTime registerDate;                // ContractMasterCollectionTransferHistory.registerDate (계약마스터_수금이관이력.등록일자)

    private String previousCollectionEmployeeName;     // Employee.employeeName (previousCollectionEmployeeCode)
    private String currentCollectionEmployeeName;      // Employee.employeeName (currentCollectionEmployeeCode)
    private String recruitEmployeeName;                // Employee.employeeName (recruitEmployeeCode)

    // ContractMaster JOIN
    private String insuranceCompanyName;               // SY_HRCODE (보험사코드→명)
    private String productName;                        // ContractMaster.productName
    private Long originalPremium;                      // ContractMaster.originalPremium
    private Long monthlyConvertedPremium;              // ContractMaster.monthlyConvertedPremium
    private String paymentCycle;                       // ContractMaster.paymentCycle
    private String contractDate;                       // ContractMaster.contractDate
    private String maturityDate;                       // ContractMaster.maturityDate
    private String contractStatus;                     // ContractMaster.contractStatus
    private String contractStatusName;                 // SY_HRCODE (계약상태코드→명)
    private String Status;                             // ContractMaster.Status
    private String contractorName;                     // ContractMaster.contractorName
    private String insuredName;                        // ContractMaster.insuredName
    private String lastPaymentDate;                    // ContractMaster.lastPaymentDate
    private String lastPaymentMonth;                   // ContractMaster.lastPaymentMonth
    private String recruitEmployeeCode;                // ContractMaster.recruitEmployeeCode

    // Employee.directStore → StoreMaster.storeName
    private String collectionBusinessUnitName;
    private String collectionHeadquartersName;
    private String previousBusinessUnitName;
    private String previousHeadquartersName;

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
