package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_DashBoard_일일집계_FP")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyDashBoardOOSummaryFP.Id.class)
public class SyDashBoardOOSummaryFP {

    @jakarta.persistence.Id
    @Column(name = "집계일자", length = 8)
    private String summaryDateValue;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "직책", length = 20)
    private String colUnnamed;

    @Column(name = "직급", length = 20)
    private String positionGrade;

    @Column(name = "위촉일자", length = 8)
    private String commissionDate;

    @Column(name = "해촉일자", length = 8)
    private String dismissalDate;

    @Column(name = "위촉차월")
    private Integer commission2;

    @Column(name = "재적대상여부")
    private Integer Yn;

    @Column(name = "가동재적여부")
    private Integer Yn2;

    @Column(name = "직상점포코드", length = 10)
    private String directStoreCode;

    @Column(name = "본부", length = 10)
    private String headquartersCode;

    @Column(name = "본부명", length = 100)
    private String headquartersName;

    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @Column(name = "지점명", length = 100)
    private String subBranchName;

    @Column(name = "팀", length = 10)
    private String teamCode;

    @Column(name = "팀명", length = 100)
    private String teamName;

    @Column(name = "건수", precision = 10, scale = 1)
    private BigDecimal count;

    @Column(name = "MC")
    private Long mc;

    @Column(name = "MIP")
    private Long mip;

    @Column(name = "AvgCase", precision = 4, scale = 1)
    private BigDecimal avgCase;

    @Column(name = "AvgMC")
    private Long avgMC;

    @Column(name = "AvgMIP")
    private Long avgMIP;

    @Column(name = "건수1", precision = 10, scale = 1)
    private BigDecimal count1;

    @Column(name = "MC1")
    private Long mc1;

    @Column(name = "MIP1")
    private Long mip1;

    @Column(name = "건수2", precision = 10, scale = 1)
    private BigDecimal count2;

    @Column(name = "MC2")
    private Long mc2;

    @Column(name = "MIP2")
    private Long mip2;

    @Column(name = "건수3", precision = 10, scale = 1)
    private BigDecimal count3;

    @Column(name = "MC3")
    private Long mc3;

    @Column(name = "MIP3")
    private Long mip3;

    @Column(name = "건수4", precision = 10, scale = 1)
    private BigDecimal count4;

    @Column(name = "MC4")
    private Long mc4;

    @Column(name = "MIP4")
    private Long mip4;

    @Column(name = "건수5", precision = 10, scale = 1)
    private BigDecimal count5;

    @Column(name = "MC5")
    private Long mc5;

    @Column(name = "MIP5")
    private Long mip5;

    @Column(name = "건수6", precision = 10, scale = 1)
    private BigDecimal count6;

    @Column(name = "MC6")
    private Long mc6;

    @Column(name = "MIP6")
    private Long mip6;

    @Column(name = "유지율_2_6응당", precision = 4, scale = 1)
    private BigDecimal maintenanceRate_2_6;

    @Column(name = "유지율_2_6응당_유지")
    private Long maintenanceRate_2_6_Maintenance;

    @Column(name = "유지율_2_6응당_모집")
    private Long maintenanceRate_2_62;

    @Column(name = "유지율_2_13확정", precision = 4, scale = 1)
    private BigDecimal maintenanceRate_2_13;

    @Column(name = "유지율_2_13확정_유지")
    private Long maintenanceRate_2_13_Maintenance;

    @Column(name = "유지율_2_13확정_모집")
    private Long maintenanceRate_2_132;

    @Column(name = "유지율_2_25IQA", precision = 4, scale = 1)
    private BigDecimal maintenanceRate_2_25IQA;

    @Column(name = "유지율_2_25IQA_유지")
    private Long maintenanceRate_2_25IQA_Maintenance;

    @Column(name = "유지율_2_25IQA_모집")
    private Long maintenanceRate_2_25IQA2;

    @Column(name = "유지율_2_13응당", precision = 4, scale = 1)
    private BigDecimal maintenanceRate_2_133;

    @Column(name = "유지율_2_13응당_유지")
    private Long maintenanceRate_2_13_Maintenance2;

    @Column(name = "유지율_2_13응당_모집")
    private Long maintenanceRate_2_134;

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

    @Column(name = "MMC_Point")
    private Long mmcPoint;

    @Column(name = "달성율_Point", precision = 4, scale = 1)
    private BigDecimal Rate_Point;

    @Column(name = "MMC_유지율", precision = 4, scale = 1)
    private BigDecimal mMC_MaintenanceRate;

    @Column(name = "잔여_MMC")
    private Long MMC;

    @Column(name = "당월_met_건수", precision = 10, scale = 1)
    private BigDecimal currentMonth_met_Count;

    @Column(name = "당월_met_mc")
    private Long currentMonth_met_mc;

    @Column(name = "당월_met_mip")
    private Long currentMonth_met_mip;

    @Column(name = "당월_타생보_건수", precision = 10, scale = 1)
    private BigDecimal currentMonth__Count;

    @Column(name = "당월_타생보_mc")
    private Long currentMonth__mc;

    @Column(name = "당월_타생보_mip")
    private Long currentMonth__mip;

    @Column(name = "당월_타손보_건수", precision = 10, scale = 1)
    private BigDecimal currentMonth__Count2;

    @Column(name = "당월_타손보_mc")
    private Long currentMonth__mc2;

    @Column(name = "당월_타손보_mip")
    private Long currentMonth__mip2;

    @Column(name = "보수교육_생보", length = 10)
    private String Education;

    @Column(name = "보수교육_손보", length = 10)
    private String Education2;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String summaryDateValue;
        private String employeeCode;
    }
}