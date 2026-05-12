package com.appdoggaebi.megaliferootback.compliance.domain.dto;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskImperfectSales;
import lombok.Data;

@Data
public class Dto3_ImperfectSales {

    private Integer Number;
    private String processDate;
    private String insuranceCompanyCode;
    private String policyNumber;
    private String relatedEmployeeCode;
    private String Code;
    private String colUnnamed;
    private String remarks;

    public Dto3_ImperfectSales(RiskImperfectSales entity) {
        this.Number = entity.getNumber();
        this.processDate = entity.getProcessDate();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.policyNumber = entity.getPolicyNumber();
        this.relatedEmployeeCode = entity.getRelatedEmployeeCode();
        this.Code = entity.getCode();
        this.colUnnamed = entity.getColUnnamed();
        this.remarks = entity.getRemarks();
    }
}
