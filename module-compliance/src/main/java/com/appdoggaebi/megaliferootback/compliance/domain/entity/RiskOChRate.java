package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_연체율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskOChRate.Id.class)
public class RiskOChRate {

    @jakarta.persistence.Id
    @Column(name = "기준년월", length = 6)
    private String baseMonth;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "M0_모집고")
    private Long m0;

    @Column(name = "M0_유지고")
    private Long m0_Maintenance;

    @Column(name = "M0_연체율", precision = 5, scale = 1)
    private BigDecimal m0_OverdueRate;

    @Column(name = "M1_모집고")
    private Long m1;

    @Column(name = "M1_유지고")
    private Long m1_Maintenance;

    @Column(name = "M1_연체율", precision = 5, scale = 1)
    private BigDecimal m1_OverdueRate;

    @Column(name = "M2_모집고")
    private Long m2;

    @Column(name = "M2_유지고")
    private Long m2_Maintenance;

    @Column(name = "M2_연체율", precision = 5, scale = 1)
    private BigDecimal m2_OverdueRate;

    @Column(name = "M3_모집고")
    private Long m3;

    @Column(name = "M3_유지고")
    private Long m3_Maintenance;

    @Column(name = "M3_연체율", precision = 5, scale = 1)
    private BigDecimal m3_OverdueRate;

    @Column(name = "M4_모집고")
    private Long m4;

    @Column(name = "M4_유지고")
    private Long m4_Maintenance;

    @Column(name = "M4_연체율", precision = 5, scale = 1)
    private BigDecimal m4_OverdueRate;

    @Column(name = "M5_모집고")
    private Long m5;

    @Column(name = "M5_유지고")
    private Long m5_Maintenance;

    @Column(name = "M5_연체율", precision = 5, scale = 1)
    private BigDecimal m5_OverdueRate;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String baseMonth;
        private String employeeCode;
        private String insuranceCompanyCode;
    }
}