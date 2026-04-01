package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "Interface_계약_유지율_보험사항목별")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(InterfaceContractMaintenanceRateInsuranceCompanyItemBy.Id.class)
public class InterfaceContractMaintenanceRateInsuranceCompanyItemBy {

    @jakarta.persistence.Id
    @Column(name = "산출년월", length = 6)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "유지율구분", length = 20)
    private String maintenanceRateType;

    @Column(name = "모집고", columnDefinition = "float")
    private Double colUnnamed2;

    @Column(name = "유지고", columnDefinition = "float")
    private Double maintenance;

    @Column(name = "유지율", columnDefinition = "float")
    private Double maintenanceRate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String colUnnamed;
        private String employeeCode;
        private String insuranceCompanyCode;
        private String maintenanceRateType;
    }
}