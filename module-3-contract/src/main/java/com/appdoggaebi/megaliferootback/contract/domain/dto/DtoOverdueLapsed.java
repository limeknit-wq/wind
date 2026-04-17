package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import lombok.Data;

@Data
public class DtoOverdueLapsed {

    private String insuranceCompanyCode;
    private String policyNumber;
    private String contractDate;
    private String contractStatus;
    private String Status;
    private String recruitEmployeeCode;
    private String collectionEmployeeCode;
    private String productName;
    private String contractorName;
    private String insuredName;
    private Long originalPremium;
    private Long lastPaymentInstallment;
    private String lastPaymentDate;
    private String lastPaymentMonth;
    private String paymentCycle;
    private String paymentDueName;
    private String insurancePeriod;
    private String maturityDate;

    // enrichment
    private String insuranceCompanyName;
    private String recruitEmployeeName;
    private String collectionEmployeeName;
    private String contractStatusName;
    private String collectionStatus; // 수납상태 (연체/실효 등) — 계산값
    private String collectionDirectStoreCode; // 수금_직상점포
    private String businessUnitName;
    private String headquartersName;
    private String subBranchName;
    private String centerName;
    private String teamName;

    public DtoOverdueLapsed(ContractMaster entity) {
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
    }
}
