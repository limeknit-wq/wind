package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "위험예치준비금")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(OHOChJBG.Id.class)
public class OHOChJBG {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Integer installment;

    @jakarta.persistence.Id
    @Column(name = "지급구분", length = 10)
    private String paymentType;

    @Column(name = "세전지급총액")
    private Long preTaxTotalPayment;

    @Column(name = "적립율", precision = 7, scale = 3)
    private BigDecimal accumulationRate;

    @Column(name = "당월적립액")
    private Long currentMonthAccumulation;

    @Column(name = "누적적립액")
    private Long Accumulation;

    @Column(name = "이자액")
    private Long colUnnamed;

    @Column(name = "누적이자액")
    private Long colUnnamed2;

    @Column(name = "이자과세")
    private Long colUnnamed3;

    @Column(name = "예상세후수령액")
    private Long Detail;

    @Column(name = "지급액")
    private Long paymentAmount;

    @Column(name = "지급율", precision = 7, scale = 3)
    private BigDecimal paymentRate;

    @Column(name = "비고", length = 200)
    private String remarks;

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
        private String performanceMonth;
        private String headquartersCode;
        private String employeeCode;
        private Integer installment;
        private String paymentType;
    }
}