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
@Table(name = "계약_유지율_03_보험사별_고액계약")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractMaintenanceRate03InsuranceCompanyByGOContract.Id.class)
public class ContractMaintenanceRate03InsuranceCompanyByGOContract {

    @jakarta.persistence.Id
    @Column(name = "산출년월", length = 6)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "모집사원코드", length = 10)
    private String recruitEmployeeCode;

    @Column(name = "확정2_모집고", columnDefinition = "float")
    private Double col2;

    @Column(name = "확정2_유지고", columnDefinition = "float")
    private Double col2_Maintenance;

    @Column(name = "확정2_유지율", columnDefinition = "float")
    private Double col2_MaintenanceRate;

    @Column(name = "확정4_모집고", columnDefinition = "float")
    private Double col4;

    @Column(name = "확정4_유지고", columnDefinition = "float")
    private Double col4_Maintenance;

    @Column(name = "확정4_유지율", columnDefinition = "float")
    private Double col4_MaintenanceRate;

    @Column(name = "확정7_모집고", columnDefinition = "float")
    private Double col7;

    @Column(name = "확정7_유지고", columnDefinition = "float")
    private Double col7_Maintenance;

    @Column(name = "확정7_유지율", columnDefinition = "float")
    private Double col7_MaintenanceRate;

    @Column(name = "확정13_모집고", columnDefinition = "float")
    private Double col13;

    @Column(name = "확정13_유지고", columnDefinition = "float")
    private Double col13_Maintenance;

    @Column(name = "확정13_유지율", columnDefinition = "float")
    private Double col13_MaintenanceRate;

    @Column(name = "확정14_모집고", columnDefinition = "float")
    private Double col14;

    @Column(name = "확정14_유지고", columnDefinition = "float")
    private Double col14_Maintenance;

    @Column(name = "확정14_유지율", columnDefinition = "float")
    private Double col14_MaintenanceRate;

    @Column(name = "확정18_모집고", columnDefinition = "float")
    private Double col18;

    @Column(name = "확정18_유지고", columnDefinition = "float")
    private Double col18_Maintenance;

    @Column(name = "확정18_유지율", columnDefinition = "float")
    private Double col18_MaintenanceRate;

    @Column(name = "확정19_모집고", columnDefinition = "float")
    private Double col19;

    @Column(name = "확정19_유지고", columnDefinition = "float")
    private Double col19_Maintenance;

    @Column(name = "확정19_유지율", columnDefinition = "float")
    private Double col19_MaintenanceRate;

    @Column(name = "확정24_모집고", columnDefinition = "float")
    private Double col24;

    @Column(name = "확정24_유지고", columnDefinition = "float")
    private Double col24_Maintenance;

    @Column(name = "확정24_유지율", columnDefinition = "float")
    private Double col24_MaintenanceRate;

    @Column(name = "확정25_모집고", columnDefinition = "float")
    private Double col25;

    @Column(name = "확정25_유지고", columnDefinition = "float")
    private Double col25_Maintenance;

    @Column(name = "확정25_유지율", columnDefinition = "float")
    private Double col25_MaintenanceRate;

    @Column(name = "확정36_모집고", columnDefinition = "float")
    private Double col36;

    @Column(name = "확정36_유지고", columnDefinition = "float")
    private Double col36_Maintenance;

    @Column(name = "확정36_유지율", columnDefinition = "float")
    private Double col36_MaintenanceRate;

    @Column(name = "확정2_6_모집고", columnDefinition = "float")
    private Double col2_6;

    @Column(name = "확정2_6_유지고", columnDefinition = "float")
    private Double col2_6_Maintenance;

    @Column(name = "확정2_6_유지율", columnDefinition = "float")
    private Double col2_6_MaintenanceRate;

    @Column(name = "확정2_13_모집고", columnDefinition = "float")
    private Double col2_13;

    @Column(name = "확정2_13_유지고", columnDefinition = "float")
    private Double col2_13_Maintenance;

    @Column(name = "확정2_13_유지율", columnDefinition = "float")
    private Double col2_13_MaintenanceRate;

    @Column(name = "확정2_19_모집고", columnDefinition = "float")
    private Double col2_19;

    @Column(name = "확정2_19_유지고", columnDefinition = "float")
    private Double col2_19_Maintenance;

    @Column(name = "확정2_19_유지율", columnDefinition = "float")
    private Double col2_19_MaintenanceRate;

    @Column(name = "확정2_25_모집고", columnDefinition = "float")
    private Double col2_25;

    @Column(name = "확정2_25_유지고", columnDefinition = "float")
    private Double col2_25_Maintenance;

    @Column(name = "확정2_25_유지율", columnDefinition = "float")
    private Double col2_25_MaintenanceRate;

    @Column(name = "확정2_36_모집고", columnDefinition = "float")
    private Double col2_36;

    @Column(name = "확정2_36_유지고", columnDefinition = "float")
    private Double col2_36_Maintenance;

    @Column(name = "확정2_36_유지율", columnDefinition = "float")
    private Double col2_36_MaintenanceRate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String colUnnamed;
        private String insuranceCompanyCode;
        private String recruitEmployeeCode;
    }
}