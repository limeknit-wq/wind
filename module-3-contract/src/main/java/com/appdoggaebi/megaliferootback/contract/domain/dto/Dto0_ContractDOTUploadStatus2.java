package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractDOTUploadStatus2;
import lombok.Data;

@Data
public class Dto0_ContractDOTUploadStatus2 {

    private String insuranceCompanyCode;
    private String insuranceCompanyName;
    private String DateValue;
    private String retentionStandard;
    private String retentionUploadDateValue;
    private String remarks;
    private String modifier;
    private String modifyDate;
    private String registrar;
    private String registerDate;

    public Dto0_ContractDOTUploadStatus2(ContractDOTUploadStatus2 entity) {
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.DateValue = entity.getDateValue();
        this.retentionStandard = entity.getRetentionStandard();
        this.retentionUploadDateValue = entity.getRetentionUploadDateValue();
        this.remarks = entity.getRemarks();
        this.modifier = entity.getModifier();
        this.modifyDate = entity.getModifyDate() != null ? entity.getModifyDate().toLocalDate().toString() : null;
        this.registrar = entity.getRegistrar();
        this.registerDate = entity.getRegisterDate() != null ? entity.getRegisterDate().toLocalDate().toString() : null;
    }
}
