package com.appdoggaebi.megaliferootback.contract.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.IdClass;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.io.Serializable;

@Entity
@Table(name = "계약_유지율_구분별계약기간")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractMaintenanceRateTypeByContractGG.Id.class)
public class ContractMaintenanceRateTypeByContractGG {

    @jakarta.persistence.Id
    @Column(name = "산출년월", length = 6)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "계약시작일자", length = 8)
    private String contractStartDate;

    @jakarta.persistence.Id
    @Column(name = "계약종료일자", length = 8)
    private String contractEndDate;

    @jakarta.persistence.Id
    @Column(name = "유지율구분", length = 50)
    private String maintenanceRateType;

    @Column(name = "유지회차")
    private Integer maintenanceInstallment;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String colUnnamed;
        private String contractStartDate;
        private String contractEndDate;
        private String maintenanceRateType;
    }
}