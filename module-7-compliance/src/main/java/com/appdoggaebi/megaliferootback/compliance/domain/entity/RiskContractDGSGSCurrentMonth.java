package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_계약다건설계사_당월")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskContractDGSGSCurrentMonth.Id.class)
public class RiskContractDGSGSCurrentMonth {

    @jakarta.persistence.Id
    @Column(name = "기준년월", length = 6)
    private String baseMonth;

    @jakarta.persistence.Id
    @Column(name = "관련사원코드", length = 10)
    private String relatedEmployeeCode;

    @Column(name = "인사유의자여부", length = 10)
    private String Yn;

    @Column(name = "전전월_건수")
    private Long PreviousMonth_Count;

    @Column(name = "전전월_보험료")
    private Long PreviousMonth_Premium;

    @Column(name = "직전월_건수")
    private Long PreviousMonth_Count2;

    @Column(name = "직전월_보험료")
    private Long PreviousMonth_Premium2;

    @Column(name = "당월_건수")
    private Long currentMonth_Count;

    @Column(name = "당월_보험료")
    private Long currentMonth_Premium;

    @Column(name = "보장_건수")
    private Long Count;

    @Column(name = "보장_보험료")
    private Long Premium;

    @Column(name = "저축_건수")
    private Long Count2;

    @Column(name = "저축_보험료")
    private Long Premium2;

    @Column(name = "종신_건수")
    private Long Count3;

    @Column(name = "종신_보험료")
    private Long Premium3;

    @Column(name = "종신_건수비율", precision = 6, scale = 2)
    private BigDecimal CountRate;

    @Column(name = "종신_보험료비율", precision = 6, scale = 2)
    private BigDecimal PremiumRate;

    @Column(name = "보증보험가입합")
    private Long guaranteeInsurance;

    @Column(name = "RMS등급", length = 20)
    private String rMSGrade;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String baseMonth;
        private String relatedEmployeeCode;
    }
}