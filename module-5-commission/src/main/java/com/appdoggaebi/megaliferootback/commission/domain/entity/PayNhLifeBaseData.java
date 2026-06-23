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
@Table(name = "Pay_NH생명_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayNhLifeBaseData.Id.class)
public class PayNhLifeBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "정산CPC성과")
    private Long settlementCPCPerformance;

    @Column(name = "GA생산성수수료율", precision = 18, scale = 4)
    private BigDecimal gACommissionRate;

    @Column(name = "GA성과수수료율연금", precision = 18, scale = 4)
    private BigDecimal gAPerformanceCommissionRate;

    @Column(name = "GA성과수수료율기타", precision = 18, scale = 4)
    private BigDecimal gAPerformanceCommissionRateEtc;

    @Column(name = "GA성과수수료율보장기타", precision = 18, scale = 4)
    private BigDecimal gAPerformanceCommissionRateEtc2;

    @Column(name = "사무지원율", precision = 18, scale = 4)
    private BigDecimal Rate;

    @Column(name = "불완전판매차감률", precision = 18, scale = 4)
    private BigDecimal imperfectSales;

    @Column(name = "효율수수료율", precision = 18, scale = 4)
    private BigDecimal RateCommissionRate;

    @Column(name = "우수GA생산성_보장", precision = 18, scale = 4)
    private BigDecimal GA;

    @Column(name = "우수GA생산성_저축", precision = 18, scale = 4)
    private BigDecimal GA2;

    @Column(name = "GA성과수수료율통합", precision = 18, scale = 4)
    private BigDecimal gAPerformanceCommissionRate2;

    @Column(name = "GA성과수수료율_마이초이스NH종신", precision = 18, scale = 4)
    private BigDecimal gAPerformanceCommissionRate_NH;

    @Column(name = "GA성과수수료율_마이초이스NH종신_13회차", precision = 18, scale = 2)
    private BigDecimal gAPerformanceCommissionRate_NH_13Installment;

    @Column(name = "GA성과수수료율_그룹A", precision = 18, scale = 4)
    private BigDecimal gAPerformanceCommissionRate_A;

    @Column(name = "GA성과수수료율_그룹A_13회차", precision = 18, scale = 2)
    private BigDecimal gAPerformanceCommissionRate_A_13Installment;

    @Column(name = "GA성과수수료율_그룹B", precision = 18, scale = 4)
    private BigDecimal gAPerformanceCommissionRate_B;

    @Column(name = "GA성과수수료율_그룹B_13회차", precision = 18, scale = 2)
    private BigDecimal gAPerformanceCommissionRate_B_13Installment;

    @Column(name = "GA성과수수료율_그룹C", precision = 18, scale = 4)
    private BigDecimal gAPerformanceCommissionRate_C;

    @Column(name = "GA성과수수료율_그룹C_13회차", precision = 18, scale = 2)
    private BigDecimal gAPerformanceCommissionRate_C_13Installment;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}