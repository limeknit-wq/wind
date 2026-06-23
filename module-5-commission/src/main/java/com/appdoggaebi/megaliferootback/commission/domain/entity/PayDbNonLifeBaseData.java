package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.IdClass;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.io.Serializable;
import java.math.BigDecimal;

@Entity
@Table(name = "Pay_DB손보_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayDbNonLifeBaseData.Id.class)
public class PayDbNonLifeBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "당월손해율", precision = 18, scale = 4)
    private BigDecimal currentMonthRate;

    @Column(name = "할증X")
    private Long X;

    @Column(name = "적용율", precision = 18, scale = 4)
    private BigDecimal appliedRate;

    @Column(name = "할증영수보험료")
    private Long Premium;

    @Column(name = "자보성과비사업용")
    private Long PerformanceBusiness;

    @Column(name = "자보성과사업용")
    private Long PerformanceBusiness2;

    @Column(name = "자보성과지급실적")
    private Long PerformancePaymentPerformance2;

    @Column(name = "자보성과지급율", precision = 18, scale = 4)
    private BigDecimal PerformancePaymentRate;

    @Column(name = "자보성과지급액")
    private Long PerformancePaymentAmount;

    @Column(name = "일반성과지급액")
    private Long PerformancePaymentAmount2;

    @Column(name = "자보이익지급액")
    private Long PaymentAmount;

    @Column(name = "자보이익성과지급실적")
    private Long PerformancePaymentPerformance22;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}