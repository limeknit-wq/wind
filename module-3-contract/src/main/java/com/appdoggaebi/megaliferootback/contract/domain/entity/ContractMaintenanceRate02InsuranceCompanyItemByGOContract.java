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
@Table(name = "계약_유지율_02_보험사항목별_고액계약")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractMaintenanceRate02InsuranceCompanyItemByGOContract.Id.class)
public class ContractMaintenanceRate02InsuranceCompanyItemByGOContract {

    @jakarta.persistence.Id
    @Column(name = "산출년월", length = 6)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "모집사원코드", length = 10)
    private String recruitEmployeeCode;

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
        private String insuranceCompanyCode;
        private String recruitEmployeeCode;
        private String maintenanceRateType;
    }
}