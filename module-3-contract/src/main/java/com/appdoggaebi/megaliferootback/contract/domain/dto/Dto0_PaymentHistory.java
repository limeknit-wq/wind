package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.CollectionInfo;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto0_PaymentHistory {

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
    private String collectionStatus;
    private String collectionMethod;
    private LocalDateTime collectionRegisterDate;

    public Dto0_PaymentHistory(CollectionInfo entity) {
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
        this.collectionStatus = entity.getCollectionStatus();
        this.collectionRegisterDate = entity.getCollectionRegisterDate();
    }
}
