package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterCollectionTransferHistory;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto3_CollectionTransfer {

    // 이관이력 필드
    private String insuranceCompanyCode;
    private String policyNumber;
    private Integer serialNumber;
    private String transferType;
    private String previousCollectionEmployeeCode;
    private String currentCollectionEmployeeCode;
    private String transferDate;
    private String transferReason;
    private String registerEmployeeCode;
    private LocalDateTime registerDate;

    // enrichment - 사원명
    private String previousCollectionEmployeeName;
    private String currentCollectionEmployeeName;
    private String recruitEmployeeName;

    // enrichment - 계약정보 (ContractMaster JOIN)
    private String insuranceCompanyName;
    private String productName;
    private Long originalPremium;
    private Long monthlyConvertedPremium;
    private String paymentCycle;
    private String contractDate;
    private String maturityDate;
    private String contractStatus;
    private String contractStatusName;
    private String Status;
    private String contractorName;
    private String insuredName;
    private String lastPaymentDate;
    private String lastPaymentMonth;
    private String recruitEmployeeCode;

    // enrichment - 조직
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
