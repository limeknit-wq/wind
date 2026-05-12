package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractStatusHistory;
import lombok.Data;

@Data
public class Dto0_ContractStatusHistory {

    private String insuranceCompanyCode;
    private String policyNumber;
    private Long serialNumber;
    private String startDate;
    private String endDate;
    private String productCode;
    private Integer installment;
    private String contractStatus;
    private String contractDetailStatus;
    private Long paidPremium;
    private Long actualPaidPremium;
    private Long insurerConvertedP1stYear;
    private Long insurerConvertedP2ndYear;
    private Long insurerConvertedP3rdYear;
    private Long convertedP1stYear;
    private Long convertedP2ndYear;
    private Long convertedP3rdYear;
    private Long mc1stYear;
    private Long mc2ndYear;
    private Long mc3rdYear;
    private String changeType;
    private String contractStatusInsurer;
    private String remarks;
    private Integer closingId;

    public Dto0_ContractStatusHistory(ContractStatusHistory entity) {
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.policyNumber = entity.getPolicyNumber();
        this.serialNumber = entity.getSerialNumber();
        this.startDate = entity.getStartDate();
        this.endDate = entity.getEndDate();
        this.productCode = entity.getProductCode();
        this.installment = entity.getInstallment();
        this.contractStatus = entity.getContractStatus();
        this.contractDetailStatus = entity.getContractDetailStatus();
        this.paidPremium = entity.getPaidPremium();
        this.actualPaidPremium = entity.getActualPaidPremium();
        this.insurerConvertedP1stYear = entity.getInsurerConvertedP1stYear();
        this.insurerConvertedP2ndYear = entity.getInsurerConvertedP2ndYear();
        this.insurerConvertedP3rdYear = entity.getInsurerConvertedP3rdYear();
        this.convertedP1stYear = entity.getConvertedP1stYear();
        this.convertedP2ndYear = entity.getConvertedP2ndYear();
        this.convertedP3rdYear = entity.getConvertedP3rdYear();
        this.mc1stYear = entity.getMc1stYear();
        this.mc2ndYear = entity.getMc2ndYear();
        this.mc3rdYear = entity.getMc3rdYear();
        this.changeType = entity.getChangeType();
        this.contractStatusInsurer = entity.getContractStatusInsurer();
        this.remarks = entity.getRemarks();
        this.closingId = entity.getClosingId();
    }
}
