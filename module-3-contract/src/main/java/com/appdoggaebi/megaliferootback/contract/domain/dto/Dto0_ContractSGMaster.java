package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractSGMaster;
import lombok.Data;

@Data
public class Dto0_ContractSGMaster {

    private String DateValue;
    private String insuranceCompanyCode;
    private String policyNumber;
    private Long paymentInstallment;
    private Integer Number;
    private String colUnnamed;
    private String colUnnamed2;
    private Long premiumAlt;
    private String settlementBusinessCode;
    private String management;
    private String managementAgent;
    private String managementEmployeeName;
    private String colUnnamed3;
    private String Agent;
    private String EmployeeName;
    private String colUnnamed4;
    private String Agent2;
    private String EmployeeName2;
    private String contractDate;
    private String contractorName;
    private String contractor;
    private Long premium;
    private String transferDate;
    private String collectionMethod;
    private String Status;
    private String contractStatus;
    private String insurerContractStatus;
    private String paymentMethod;
    private String ContractType;
    private String ProcessingCategory;
    private Integer overdue;
    private Integer closingId;
    private Integer manualRegistration;
    private Long serialNumber;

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
