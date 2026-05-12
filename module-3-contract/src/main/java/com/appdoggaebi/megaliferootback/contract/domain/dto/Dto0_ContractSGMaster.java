package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractSGMaster;
import lombok.Data;

@Data
public class Dto0_ContractSGMaster {

    private String DateValue;                  // ContractSGMaster.DateValue
    private String insuranceCompanyCode;      // ContractSGMaster.insuranceCompanyCode
    private String policyNumber;              // ContractSGMaster.policyNumber
    private Long paymentInstallment;          // ContractSGMaster.paymentInstallment
    private Integer Number;                   // ContractSGMaster.Number
    private String colUnnamed;                // ContractSGMaster.colUnnamed
    private String colUnnamed2;               // ContractSGMaster.colUnnamed2
    private Long premiumAlt;                  // ContractSGMaster.depositPremium
    private String settlementBusinessCode;    // ContractSGMaster.settlementBusinessCode
    private String management;                // ContractSGMaster.management
    private String managementAgent;           // ContractSGMaster.managementAgent
    private String managementEmployeeName;    // ContractSGMaster.managementEmployeeName
    private String colUnnamed3;               // ContractSGMaster.colUnnamed3
    private String Agent;                     // ContractSGMaster.Agent
    private String EmployeeName;              // ContractSGMaster.EmployeeName
    private String colUnnamed4;               // ContractSGMaster.colUnnamed4
    private String Agent2;                    // ContractSGMaster.Agent2
    private String EmployeeName2;             // ContractSGMaster.EmployeeName2
    private String contractDate;              // ContractSGMaster.contractDate
    private String contractorName;            // ContractSGMaster.contractorName
    private String contractor;                // ContractSGMaster.contractor
    private Long premium;                     // ContractSGMaster.premium
    private String transferDate;              // ContractSGMaster.transferDate
    private String collectionMethod;          // ContractSGMaster.collectionMethod
    private String Status;                    // ContractSGMaster.Status
    private String contractStatus;            // ContractSGMaster.contractStatus
    private String insurerContractStatus;     // ContractSGMaster.insurerContractStatus
    private String paymentMethod;             // ContractSGMaster.paymentMethod
    private String ContractType;              // ContractSGMaster.ContractType
    private String ProcessingCategory;        // ContractSGMaster.ProcessingCategory
    private Integer overdue;                  // ContractSGMaster.overdue
    private Integer closingId;                // ContractSGMaster.closingId
    private Integer manualRegistration;       // ContractSGMaster.manualRegistration
    private Long serialNumber;                // ContractSGMaster.serialNumber

    public Dto0_ContractSGMaster(ContractSGMaster entity) {
        this.DateValue = entity.getDateValue();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.policyNumber = entity.getPolicyNumber();
        this.paymentInstallment = entity.getPaymentInstallment();
        this.Number = entity.getNumber();
        this.colUnnamed = entity.getColUnnamed();
        this.colUnnamed2 = entity.getColUnnamed2();
        this.premiumAlt = entity.getDepositPremium();
        this.settlementBusinessCode = entity.getSettlementBusinessCode();
        this.management = entity.getManagement();
        this.managementAgent = entity.getManagementAgent();
        this.managementEmployeeName = entity.getManagementEmployeeName();
        this.colUnnamed3 = entity.getColUnnamed3();
        this.Agent = entity.getAgent();
        this.EmployeeName = entity.getEmployeeName();
        this.colUnnamed4 = entity.getColUnnamed4();
        this.Agent2 = entity.getAgent2();
        this.EmployeeName2 = entity.getEmployeeName2();
        this.contractDate = entity.getContractDate();
        this.contractorName = entity.getContractorName();
        this.contractor = entity.getContractor();
        this.premium = entity.getPremium();
        this.transferDate = entity.getTransferDate();
        this.collectionMethod = entity.getCollectionMethod();
        this.Status = entity.getStatus();
        this.contractStatus = entity.getContractStatus();
        this.insurerContractStatus = entity.getInsurerContractStatus();
        this.paymentMethod = entity.getPaymentMethod();
        this.ContractType = entity.getContractType();
        this.ProcessingCategory = entity.getProcessingCategory();
        this.overdue = entity.getOverdue();
        this.closingId = entity.getClosingId();
        this.manualRegistration = entity.getManualRegistration();
        this.serialNumber = entity.getSerialNumber();
    }
}
