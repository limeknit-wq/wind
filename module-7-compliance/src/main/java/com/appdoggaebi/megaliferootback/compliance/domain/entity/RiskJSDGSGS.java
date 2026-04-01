package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_종신다건설계사")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskJSDGSGS.Id.class)
public class RiskJSDGSGS {

    @jakarta.persistence.Id
    @Column(name = "기준년월", length = 6)
    private String baseMonth;

    @jakarta.persistence.Id
    @Column(name = "관련사원코드", length = 10)
    private String relatedEmployeeCode;

    @Column(name = "진행상태", length = 10)
    private String progressStatus;

    @Column(name = "인사유의자여부", length = 10)
    private String Yn;

    @Column(name = "사유등록", length = 400)
    private String Registration;

    @Column(name = "전전월건수")
    private Integer twoMonthsAgoPreviousMonthCount;

    @Column(name = "전전월보험료")
    private Long twoMonthsAgoPreviousMonthPremium;

    @Column(name = "전월건수")
    private Integer previousMonthCount;

    @Column(name = "전월보험료")
    private Long previousMonthPremium;

    @Column(name = "종신건수")
    private Integer Count;

    @Column(name = "종신보험료")
    private Long Premium;

    @Column(name = "신계약건수")
    private Integer newContractCount;

    @Column(name = "신계약보험료")
    private Long newContractPremium;

    @Column(name = "종신건수비율", precision = 6, scale = 1)
    private BigDecimal CountRate;

    @Column(name = "종신보험료비율", precision = 6, scale = 1)
    private BigDecimal PremiumRate;

    @Column(name = "유지율_13회차", precision = 6, scale = 1)
    private BigDecimal maintenanceRate_13Installment;

    @Column(name = "유지율_18회차", precision = 6, scale = 1)
    private BigDecimal maintenanceRate_18Installment;

    @Column(name = "유지율_25회차", precision = 6, scale = 1)
    private BigDecimal maintenanceRate_25Installment;

    @Column(name = "보증보험합계")
    private Long guaranteeInsuranceTotal;

    @Column(name = "RMS등급", length = 10)
    private String rMSGrade;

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
        private String baseMonth;
        private String relatedEmployeeCode;
    }
}