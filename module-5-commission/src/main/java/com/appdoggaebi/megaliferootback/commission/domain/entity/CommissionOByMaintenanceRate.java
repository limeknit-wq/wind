package com.appdoggaebi.megaliferootback.commission.domain.entity;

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
@Table(name = "수수료_인별유지율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommissionOByMaintenanceRate.Id.class)
public class CommissionOByMaintenanceRate {

    @jakarta.persistence.Id
    @Column(name = "마감년월", length = 6)
    private String closingMonth;

    @jakarta.persistence.Id
    @Column(name = "설계사코드", length = 8)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "설계사명", length = 10)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "모집2_25회확정", length = 15)
    private String col2_25;

    @jakarta.persistence.Id
    @Column(name = "유지2_25회확정", length = 15)
    private String maintenance2_25;

    @jakarta.persistence.Id
    @Column(name = "유지율2_25회확정", length = 7)
    private String maintenanceRate2_25;

    @jakarta.persistence.Id
    @Column(name = "모집2_6회응당", length = 15)
    private String col2_6;

    @jakarta.persistence.Id
    @Column(name = "유지2_6응당", length = 15)
    private String maintenance2_6;

    @jakarta.persistence.Id
    @Column(name = "유지율2_6회응당", length = 7)
    private String maintenanceRate2_6;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closingMonth;
        private String Code;
        private String Name;
        private String col2_25;
        private String maintenance2_25;
        private String maintenanceRate2_25;
        private String col2_6;
        private String maintenance2_6;
        private String maintenanceRate2_6;
    }
}