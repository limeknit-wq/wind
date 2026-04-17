package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaintenanceRateTypeByContractGG;
import lombok.Data;

@Data
public class DtoRetentionRateTerm {

    private String calculationMonth;
    private String contractStartDate;
    private String contractEndDate;
    private String maintenanceRateType;
    private Integer maintenanceInstallment;

    public DtoRetentionRateTerm(ContractMaintenanceRateTypeByContractGG entity) {
        this.calculationMonth = entity.getColUnnamed();
        this.contractStartDate = entity.getContractStartDate();
        this.contractEndDate = entity.getContractEndDate();
        this.maintenanceRateType = entity.getMaintenanceRateType();
        this.maintenanceInstallment = entity.getMaintenanceInstallment();
    }
}
