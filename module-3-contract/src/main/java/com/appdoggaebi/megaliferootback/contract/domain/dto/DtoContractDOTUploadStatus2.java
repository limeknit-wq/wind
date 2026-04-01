package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractDOTUploadStatus2;
import lombok.Data;

@Data
public class DtoContractDOTUploadStatus2 {

    private String insuranceCompanyCode;
    private String DateValue;
    private String retentionStandard;
    private String retentionUploadDateValue;
    private String remarks;
    private String modifier;
    private String registrar;

    public DtoContractDOTUploadStatus2(ContractDOTUploadStatus2 entity) {
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.DateValue = entity.getDateValue();
        this.retentionStandard = entity.getRetentionStandard();
        this.retentionUploadDateValue = entity.getRetentionUploadDateValue();
        this.remarks = entity.getRemarks();
        this.modifier = entity.getModifier();
        this.registrar = entity.getRegistrar();
    }
}
