package com.appdoggaebi.megaliferootback.compliance.domain.dto;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskGGSanctionRegistrationManagement;
import lombok.Data;

@Data
public class Dto10_Sanction {

    private Integer serialNumber;
    private String receptionDate;
    private String colUnnamed;
    private String Classification;
    private String Detail;
    private String sanctionCategory;
    private String sanctionDetailType;
    private String relatedEmployeeCode;
    private String remarks;

    public Dto10_Sanction(RiskGGSanctionRegistrationManagement entity) {
        this.serialNumber = entity.getSerialNumber();
        this.receptionDate = entity.getReceptionDate();
        this.colUnnamed = entity.getColUnnamed();
        this.Classification = entity.getClassification();
        this.Detail = entity.getDetail();
        this.sanctionCategory = entity.getSanctionCategory();
        this.sanctionDetailType = entity.getSanctionDetailType();
        this.relatedEmployeeCode = entity.getRelatedEmployeeCode();
        this.remarks = entity.getRemarks();
    }
}
