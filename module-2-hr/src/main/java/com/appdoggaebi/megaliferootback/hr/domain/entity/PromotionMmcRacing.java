package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "Promotion_MMC_Racing")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PromotionMmcRacing.Id.class)
public class PromotionMmcRacing {

    @jakarta.persistence.Id
    @Column(name = "기준년도", length = 4)
    private String standardYear;

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "모집MC_MET")
    private Long MC_MET;

    @Column(name = "NMC_MET")
    private Long nmcMet;

    @Column(name = "NMC_PB")
    private Long nmcPb;

    @Column(name = "NMC_타생보")
    private Long nMC;

    @Column(name = "환수예정MC_MET")
    private Long refundMC_MET;

    @Column(name = "환수예정MC_타생보")
    private Long refundMC;

    @Column(name = "Point")
    private Long point;

    @Column(name = "통산유지율_정산마감", precision = 5, scale = 2)
    private BigDecimal MaintenanceRate_SettlementClosing;

    @Column(name = "통산유지율_월마감", precision = 5, scale = 2)
    private BigDecimal MaintenanceRate_Closing;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String standardYear;
        private String performanceMonth;
        private String employeeCode;
    }
}