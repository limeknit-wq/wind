package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import lombok.Data;

@Data
public class Dto0_OverdueLapsed {

    private String insuranceCompanyCode;       // ContractMaster.insuranceCompanyCode
    private String policyNumber;               // ContractMaster.policyNumber
    private String contractDate;               // ContractMaster.contractDate
    private String contractStatus;             // ContractMaster.contractStatus
    private String Status;                     // ContractMaster.Status
    private String recruitEmployeeCode;        // ContractMaster.recruitEmployeeCode
    private String collectionEmployeeCode;     // ContractMaster.collectionEmployeeCode
    private String productName;                // ContractMaster.productName
    private String contractorName;             // ContractMaster.contractorName
    private String insuredName;                // ContractMaster.insuredName
    private Long originalPremium;              // ContractMaster.originalPremium
    private Long lastPaymentInstallment;       // ContractMaster.lastPaymentInstallment
    private String lastPaymentDate;            // ContractMaster.lastPaymentDate
    private String lastPaymentMonth;           // ContractMaster.lastPaymentMonth
    private String paymentCycle;               // ContractMaster.paymentCycle
    private String paymentDueName;             // ContractMaster.paymentDueName
    private String insurancePeriod;            // ContractMaster.insurancePeriod
    private String maturityDate;               // ContractMaster.maturityDate
    private String contractType;               // ContractMaster.contractType — DEBUG
    private String insuranceTypeCode;          // ContractMaster.insuranceTypeCode — DEBUG
    private String contractDetailStatus;       // ContractMaster.contractDetailStatus — DEBUG
    private String contractStatusInsurer;      // ContractMaster.contractStatusInsurer — DEBUG

    private String insuranceCompanyName;       // 보험사 | SY_HRCODE
    private String recruitEmployeeName;        // 모집사원명 | Employee.employeeName
    private String collectionEmployeeName;     // 사원명 | Employee.employeeName
    private String contractStatusName;         // 계약상태 | SY_HRCODE
    private String collectionStatus;           // 수납상태 | datediff(month, lastPaymentMonth, now)
    private String collectionDirectStoreCode;  // Employee.directStore
    private String businessUnitName;           // 사업단 | SyClosingEmployeeMaster.businessUnitName
    private String headquartersName;           // 본부 | SyClosingEmployeeMaster.headquartersName
    private String subBranchName;              // 지점 | SyClosingEmployeeMaster.subBranchName
    private String centerName;                 // 센터(팀) | SyClosingEmployeeMaster.name
    private String teamName;                   // 팀 | SyClosingEmployeeMaster.teamName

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
