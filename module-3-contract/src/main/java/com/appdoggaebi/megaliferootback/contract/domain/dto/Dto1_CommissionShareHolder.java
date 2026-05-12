package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionShareHolder;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
public class Dto1_CommissionShareHolder {

    private Integer contractCode;
    private String insuranceCompanyCode;
    private String policyNumber;
    private String employeeCode;
    private String shareType;
    private BigDecimal shareRate;
    private String remarks;
    private String closingMonth;
    private String registrar;
    private LocalDateTime systemDate;
    private String modifier;
    private LocalDateTime modifyDate;

    // enrichment
    private String employeeName;
    private String insuranceCompanyName;
    private String businessUnitName;
    private String headquartersName;
    private String subBranchName;
    private String centerName;
    private String teamName;

    public Dto1_CommissionShareHolder(CommissionShareHolder entity) {
        this.contractCode = entity.getContractCode();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.policyNumber = entity.getPolicyNumber();
        this.employeeCode = entity.getEmployeeCode();
        this.shareType = entity.getShareType();
        this.shareRate = entity.getShareRate();
        this.remarks = entity.getRemarks();
        this.closingMonth = entity.getClosingMonth();
        this.registrar = entity.getRegistrar();
        this.systemDate = entity.getSystemDate();
        this.modifier = entity.getModifier();
        this.modifyDate = entity.getModifyDate();
    }
}
