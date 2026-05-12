package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.CollectionInfo;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto0_PaymentHistory {

    private String collectionDate;                // ← CollectionInfo.collectionDate (수납정보_사업단.수납일자)
    private String employeeCode;                  // ← CollectionInfo.employeeCode (수납정보_사업단.사원코드)
    private String insuranceCompany;              // ← CollectionInfo.insuranceCompany (수납정보_사업단.보험사)
    private String policyNumber;                  // ← CollectionInfo.policyNumber (수납정보_사업단.증권번호)
    private Integer collectionNumber;             // ← CollectionInfo.collectionNumber (수납정보_사업단.수납번호)
    private Integer paymentInstallment;           // ← CollectionInfo.paymentInstallment (수납정보_사업단.납입회차)
    private String paymentMonth;                  // ← CollectionInfo.paymentMonth (수납정보_사업단.납입월도)
    private String paymentDate;                   // ← CollectionInfo.paymentDate (수납정보_사업단.납입일자)
    private Long premium;                         // ← CollectionInfo.premium (수납정보_사업단.보험료)
    private String productName;                   // ← CollectionInfo.productName (수납정보_사업단.상품명)
    private String contractor;                    // ← CollectionInfo.contractor (수납정보_사업단.계약자)
    private String collectionStatus;              // ← CollectionInfo.collectionStatus (수납정보_사업단.수납상태)
    private String collectionMethod;              // ← [미사용] 생성자에서 set되지 않음, 항상 null
    private LocalDateTime collectionRegisterDate; // ← CollectionInfo.collectionRegisterDate (수납정보_사업단.수납등록일)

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
