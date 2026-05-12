package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.CollectionInfo;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto0_CollectionInfo {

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
    private String agentCode;                     // ← CollectionInfo.agentCode (수납정보_사업단.사용인코드)
    private String agentName;                     // ← CollectionInfo.agentName (수납정보_사업단.사용인명)
    private String contractDate;                  // ← CollectionInfo.contractDate (수납정보_사업단.계약일자)
    private String paymentCycle;                  // ← CollectionInfo.paymentCycle (수납정보_사업단.납입주기)
    private String transferDate;                  // ← CollectionInfo.transferDate (수납정보_사업단.이체일자)
    private String collectionStatus;              // ← CollectionInfo.collectionStatus (수납정보_사업단.수납상태)
    private Integer elapsedInstallment;           // ← CollectionInfo.elapsedInstallment (수납정보_사업단.경과회차)
    private String contractTransferYn;            // ← CollectionInfo.contractTransferYn (수납정보_사업단.계약이관여부)
    private LocalDateTime contractTransferDate;   // ← CollectionInfo.contractTransferDate (수납정보_사업단.계약이관일자)
    private String category;                      // ← CollectionInfo.category (수납정보_사업단.구분)
    private String collectionEmployeeCode;        // ← CollectionInfo.collectionEmployeeCode (수납정보_사업단.수금사원코드)
    private String recruitEmployeeCode;           // ← CollectionInfo.recruitEmployeeCode (수납정보_사업단.모집사원코드)
    private String worker;                        // ← CollectionInfo.worker (수납정보_사업단.작업자)
    private LocalDateTime collectionRegisterDate; // ← CollectionInfo.collectionRegisterDate (수납정보_사업단.수납등록일)
    private Integer manualRegistration;           // ← CollectionInfo.manualRegistration (수납정보_사업단.수기등록)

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
