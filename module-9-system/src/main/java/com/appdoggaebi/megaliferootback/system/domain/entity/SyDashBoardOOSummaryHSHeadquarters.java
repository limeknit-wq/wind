package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_DashBoard_일일집계_회사본부")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyDashBoardOOSummaryHSHeadquarters.Id.class)
public class SyDashBoardOOSummaryHSHeadquarters {

    @jakarta.persistence.Id
    @Column(name = "집계일자", length = 8)
    private String summaryDateValue;

    @jakarta.persistence.Id
    @Column(name = "본부", length = 10)
    private String headquartersCode;

    @Column(name = "본부명", length = 100)
    private String headquartersName;

    @Column(name = "재적")
    private Integer colUnnamed;

    @Column(name = "재적BP대비_당월", length = 10)
    private String BP_CurrentMonth;

    @Column(name = "재적BP대비_6월", length = 10)
    private String BP_6;

    @Column(name = "재적BP대비_12월", length = 10)
    private String BP_12;

    @Column(name = "가동율", precision = 4, scale = 1)
    private BigDecimal Rate;

    @Column(name = "총건수")
    private Integer Count;

    @Column(name = "인당건수", precision = 4, scale = 1)
    private BigDecimal Count2;

    @Column(name = "총MIP")
    private Long MIP;

    @Column(name = "인당MIP", precision = 18, scale = 1)
    private BigDecimal MIP2;

    @Column(name = "유지율_2_13응당", precision = 4, scale = 1)
    private BigDecimal maintenanceRate_2_13;

    @Column(name = "유지율_2_13응당_유지")
    private Long maintenanceRate_2_13_Maintenance;

    @Column(name = "유지율_2_13응당_모집")
    private Long maintenanceRate_2_132;

    @Column(name = "유지율_13확정", precision = 4, scale = 1)
    private BigDecimal maintenanceRate_13;

    @Column(name = "유지율_13확정_유지")
    private Long maintenanceRate_13_Maintenance;

    @Column(name = "유지율_13확정_모집")
    private Long maintenanceRate_132;

    @Column(name = "유지율_25확정", precision = 4, scale = 1)
    private BigDecimal maintenanceRate_25;

    @Column(name = "유지율_25확정_유지")
    private Long maintenanceRate_25_Maintenance;

    @Column(name = "유지율_25확정_모집")
    private Long maintenanceRate_252;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String summaryDateValue;
        private String headquartersCode;
    }
}