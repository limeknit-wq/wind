package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "RiskJisa_업적추이")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskJisaOJChO.Id.class)
public class RiskJisaOJChO {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "인사유의자", length = 1)
    private String colUnnamed;

    @Column(name = "기지급수수료3")
    private Long PaidCommission3;

    @Column(name = "기지급수수료3_환수")
    private Long PaidCommission3_Refund;

    @Column(name = "기지급수수료2")
    private Long PaidCommission2;

    @Column(name = "기지급수수료2_환수")
    private Long PaidCommission2_Refund;

    @Column(name = "기지급수수료1")
    private Long PaidCommission1;

    @Column(name = "기지급수수료1_환수")
    private Long PaidCommission1_Refund;

    @Column(name = "당월수수료")
    private Long currentMonthCommission;

    @Column(name = "당월수수료_환수")
    private Long currentMonthCommission_Refund;

    @Column(name = "전월대비신장율")
    private Integer previousMonthRate;

    @Column(name = "당월점유율_환수")
    private Integer currentMonthRate_Refund;

    @Column(name = "삼개월평균")
    private Long colUnnamed2;

    @Column(name = "삼개월평균_환수")
    private Long Refund;

    @Column(name = "삼개월평균대비신장율")
    private Integer Rate;

    @Column(name = "삼개월평균대비환수점유율")
    private Integer RefundRate;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String employeeCode;
    }
}