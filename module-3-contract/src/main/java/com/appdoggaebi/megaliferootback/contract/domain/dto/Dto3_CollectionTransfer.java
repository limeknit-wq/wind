package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterCollectionTransferHistory;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto3_CollectionTransfer {

    // 이관이력 필드
    private String insuranceCompanyCode;               // ContractMasterCollectionTransferHistory.insuranceCompanyCode
    private String policyNumber;                       // ContractMasterCollectionTransferHistory.policyNumber
    private Integer serialNumber;                      // ContractMasterCollectionTransferHistory.serialNumber
    private String transferType;                       // ContractMasterCollectionTransferHistory.Category
    private String previousCollectionEmployeeCode;     // ContractMasterCollectionTransferHistory.CollectionEmployeeCode
    private String currentCollectionEmployeeCode;      // ContractMasterCollectionTransferHistory.CollectionEmployeeCode2
    private String transferDate;                       // ContractMasterCollectionTransferHistory.DateValue
    private String transferReason;                     // ContractMasterCollectionTransferHistory.colUnnamed
    private String registerEmployeeCode;               // ContractMasterCollectionTransferHistory.registerEmployeeCode
    private LocalDateTime registerDate;                // ContractMasterCollectionTransferHistory.registerDate

    private String previousCollectionEmployeeName;     // 이전수금사원명 | Employee.employeeName
    private String currentCollectionEmployeeName;      // 현재수금사원명 | Employee.employeeName
    private String recruitEmployeeName;                // 모집사원명 | Employee.employeeName

    // ContractMaster JOIN
    private String insuranceCompanyName;               // 보험사명 | SY_HRCODE
    private String productName;                        // 상품명 | ContractMaster.productName
    private Long originalPremium;                      // ContractMaster.originalPremium
    private Long monthlyConvertedPremium;              // ContractMaster.monthlyConvertedPremium
    private String paymentCycle;                       // ContractMaster.paymentCycle
    private String contractDate;                       // ContractMaster.contractDate
    private String maturityDate;                       // ContractMaster.maturityDate
    private String contractStatus;                     // ContractMaster.contractStatus
    private String contractStatusName;                 // 계약상태 | SY_HRCODE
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

    public Dto3_CollectionTransfer() {}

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
