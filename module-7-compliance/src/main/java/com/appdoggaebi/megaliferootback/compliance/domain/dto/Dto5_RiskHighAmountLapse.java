package com.appdoggaebi.megaliferootback.compliance.domain.dto;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskGOContractMMaintenance;
import lombok.Data;

@Data
public class Dto5_RiskHighAmountLapse {

    private String baseMonth;
    private String insuranceCompanyCode;
    private String policyNumber;
    private String relatedEmployeeCode;
    private String progressStatus;
    private String ContractYn;
    private String Yn;
    private String ExtractionResult;
    private String ContractYn2;
    private String ContractStatus;
    private String colUnnamed;
    private Long colUnnamed2;
    private String rMSGrade;
    private String FileName;
    private String colUnnamed3;
    private String previousMonthMaintenanceYnAlt;
    private String previousMonthMaintenanceYn;

    public Dto5_RiskHighAmountLapse(RiskGOContractMMaintenance entity) {
        this.baseMonth = entity.getBaseMonth();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.policyNumber = entity.getPolicyNumber();
        this.relatedEmployeeCode = entity.getRelatedEmployeeCode();
        this.progressStatus = entity.getProgressStatus();
        this.ContractYn = entity.getContractYn();
        this.Yn = entity.getYn();
        this.ExtractionResult = entity.getExtractionResult();
        this.ContractYn2 = entity.getContractYn2();
        this.ContractStatus = entity.getContractStatus();
        this.colUnnamed = entity.getColUnnamed();
        this.colUnnamed2 = entity.getColUnnamed2();
        this.rMSGrade = entity.getRMSGrade();
        this.FileName = entity.getFileName();
        this.colUnnamed3 = entity.getColUnnamed3();
        this.previousMonthMaintenanceYnAlt = entity.getTwoMonthsAgoPreviousMonthMaintenanceYn();
        this.previousMonthMaintenanceYn = entity.getPreviousMonthMaintenanceYn();
    }
}
