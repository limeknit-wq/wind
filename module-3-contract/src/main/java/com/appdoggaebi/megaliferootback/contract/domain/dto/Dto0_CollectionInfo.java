package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.CollectionInfo;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto0_CollectionInfo {

    private String collectionDate;
    private String employeeCode;
    private String insuranceCompany;
    private String policyNumber;
    private Integer collectionNumber;
    private Integer paymentInstallment;
    private String paymentMonth;
    private String paymentDate;
    private Long premium;
    private String productName;
    private String contractor;
    private String agentCode;
    private String agentName;
    private String contractDate;
    private String paymentCycle;
    private String transferDate;
    private String collectionStatus;
    private Integer elapsedInstallment;
    private String contractTransferYn;
    private LocalDateTime contractTransferDate;
    private String category;
    private String collectionEmployeeCode;
    private String recruitEmployeeCode;
    private String worker;
    private LocalDateTime collectionRegisterDate;
    private Integer manualRegistration;

    public Dto0_CollectionInfo(CollectionInfo entity) {
        this.collectionDate = entity.getCollectionDate();
        this.employeeCode = entity.getEmployeeCode();
        this.insuranceCompany = entity.getInsuranceCompany();
        this.policyNumber = entity.getPolicyNumber();
        this.collectionNumber = entity.getCollectionNumber();
        this.paymentInstallment = entity.getPaymentInstallment();
        this.paymentMonth = entity.getPaymentMonth();
        this.paymentDate = entity.getPaymentDate();
        this.premium = entity.getPremium();
        this.productName = entity.getProductName();
        this.contractor = entity.getContractor();
        this.agentCode = entity.getAgentCode();
        this.agentName = entity.getAgentName();
        this.contractDate = entity.getContractDate();
        this.paymentCycle = entity.getPaymentCycle();
        this.transferDate = entity.getTransferDate();
        this.collectionStatus = entity.getCollectionStatus();
        this.elapsedInstallment = entity.getElapsedInstallment();
        this.contractTransferYn = entity.getContractTransferYn();
        this.contractTransferDate = entity.getContractTransferDate();
        this.category = entity.getCategory();
        this.collectionEmployeeCode = entity.getCollectionEmployeeCode();
        this.recruitEmployeeCode = entity.getRecruitEmployeeCode();
        this.worker = entity.getWorker();
        this.collectionRegisterDate = entity.getCollectionRegisterDate();
        this.manualRegistration = entity.getManualRegistration();
    }
}
