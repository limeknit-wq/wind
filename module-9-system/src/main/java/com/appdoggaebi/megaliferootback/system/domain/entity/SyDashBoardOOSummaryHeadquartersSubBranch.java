package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_DashBoard_일일집계_본부지점")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyDashBoardOOSummaryHeadquartersSubBranch.Id.class)
public class SyDashBoardOOSummaryHeadquartersSubBranch {

    @jakarta.persistence.Id
    @Column(name = "집계일자", length = 8)
    private String summaryDateValue;

    @jakarta.persistence.Id
    @Column(name = "본부", length = 10)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @Column(name = "지점명", length = 100)
    private String subBranchName;

    @Column(name = "재적")
    private Integer colUnnamed;

    @Column(name = "위촉")
    private Integer commission2;

    @Column(name = "해촉")
    private Integer colUnnamed2;

    @Column(name = "재적BP대비_당월", length = 10)
    private String BP_CurrentMonth;

    @Column(name = "재적BP대비_6월", length = 10)
    private String BP_6;

    @Column(name = "재적BP대비_12월", length = 10)
    private String BP_12;

    @Column(name = "가동율", precision = 4, scale = 1)
    private BigDecimal Rate;

    @Column(name = "가동율_멘토", precision = 4, scale = 1)
    private BigDecimal Rate2;

    @Column(name = "가동율_독립", precision = 4, scale = 1)
    private BigDecimal Rate3;

    @Column(name = "가동율_멘티", precision = 4, scale = 1)
    private BigDecimal Rate4;

    @Column(name = "가동율_일반", precision = 4, scale = 1)
    private BigDecimal Rate5;

    @Column(name = "총건수", precision = 10, scale = 1)
    private BigDecimal Count;

    @Column(name = "인당건수", precision = 4, scale = 1)
    private BigDecimal Count2;

    @Column(name = "인당건수_멘토", precision = 4, scale = 1)
    private BigDecimal Count3;

    @Column(name = "인당건수_독립", precision = 4, scale = 1)
    private BigDecimal Count4;

    @Column(name = "인당건수_멘티", precision = 4, scale = 1)
    private BigDecimal Count5;

    @Column(name = "인당건수_일반", precision = 4, scale = 1)
    private BigDecimal Count6;

    @Column(name = "총MIP")
    private Long MIP;

    @Column(name = "인당MIP", precision = 18, scale = 1)
    private BigDecimal MIP2;

    @Column(name = "인당MIP_멘토", precision = 18, scale = 1)
    private BigDecimal MIP3;

    @Column(name = "인당MIP_독립", precision = 18, scale = 1)
    private BigDecimal MIP4;

    @Column(name = "인당MIP_멘티", precision = 18, scale = 1)
    private BigDecimal MIP5;

    @Column(name = "인당MIP_일반", precision = 18, scale = 1)
    private BigDecimal MIP6;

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

    @Column(name = "순서")
    private Long sortOrder;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String summaryDateValue;
        private String headquartersCode;
        private String subBranchCode;
    }
}