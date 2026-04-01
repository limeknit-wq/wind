package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;

@Entity
@Table(name = "SY_DashBoard_일일집계_유지율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyDashBoardOOSummaryMaintenanceRate.Id.class)
public class SyDashBoardOOSummaryMaintenanceRate {

    @jakarta.persistence.Id
    @Column(name = "집계일자", length = 8)
    private String summaryDateValue;

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 10)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "기준년월", length = 6)
    private String baseMonth;

    @Column(name = "유지율26_응당_모집고")
    private Long maintenanceRate26;

    @Column(name = "유지율26_응당_유지고")
    private Long maintenanceRate26__Maintenance;

    @Column(name = "유지율26응당", precision = 4, scale = 1)
    private BigDecimal maintenanceRate262;

    @Column(name = "유지율213_확정_모집고")
    private Long maintenanceRate213;

    @Column(name = "유지율213_확정_유지고")
    private Long maintenanceRate213__Maintenance;

    @Column(name = "유지율213확정", precision = 4, scale = 1)
    private BigDecimal maintenanceRate2132;

    @Column(name = "유지율_225_IQA_모집고")
    private Long maintenanceRate_225_IQA;

    @Column(name = "유지율_225_IQA_유지고")
    private Long maintenanceRate_225_IQA_Maintenance;

    @Column(name = "유지율_225IQA", precision = 4, scale = 1)
    private BigDecimal maintenanceRate_225IQA;

    @Column(name = "유지율_213응당_모집고")
    private Long maintenanceRate_213;

    @Column(name = "유지율_213응당_유지고")
    private Long maintenanceRate_213_Maintenance;

    @Column(name = "유지율_213응당", precision = 4, scale = 1)
    private BigDecimal maintenanceRate_2132;

    @Column(name = "유지율_13확정_모집고")
    private Long maintenanceRate_13;

    @Column(name = "유지율_13확정_유지고")
    private Long maintenanceRate_13_Maintenance;

    @Column(name = "유지율_13확정", precision = 4, scale = 1)
    private BigDecimal maintenanceRate_132;

    @Column(name = "유지율_25확정_모집고")
    private Long maintenanceRate_25;

    @Column(name = "유지율_25확정_유지고")
    private Long maintenanceRate_25_Maintenance;

    @Column(name = "유지율_25확정", precision = 4, scale = 1)
    private BigDecimal maintenanceRate_252;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String summaryDateValue;
        private String headquartersCode;
        private String subBranchCode;
        private String employeeCode;
    }
}