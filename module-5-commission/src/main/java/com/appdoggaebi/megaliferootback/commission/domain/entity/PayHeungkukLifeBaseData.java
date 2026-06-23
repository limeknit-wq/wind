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
@Table(name = "Pay_흥국생명_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayHeungkukLifeBaseData.Id.class)
public class PayHeungkukLifeBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "정산성적")
    private Long settlement;

    @Column(name = "성과수수료율", precision = 18, scale = 4)
    private BigDecimal performanceCommissionRate;

    @Column(name = "모집수수료율", precision = 18, scale = 4)
    private BigDecimal CommissionRate;

    @Column(name = "유지선지급", precision = 18, scale = 4)
    private BigDecimal maintenanceAdvancePayment;

    @Column(name = "초기지원수수료율", precision = 18, scale = 4)
    private BigDecimal CommissionRate2;

    @Column(name = "사무지원수수료율", precision = 18, scale = 4)
    private BigDecimal CommissionRate3;

    @Column(name = "계약관리수수료율", precision = 18, scale = 4)
    private BigDecimal contractManagementCommissionRate;

    @Column(name = "보장성판매율", precision = 18, scale = 4)
    private BigDecimal SalesRate;

    @Column(name = "운영지원율", precision = 18, scale = 4)
    private BigDecimal Rate;

    @Column(name = "변액판매율", precision = 18, scale = 4)
    private BigDecimal SalesRate2;

    @Column(name = "성과추가지급율", precision = 18, scale = 4)
    private BigDecimal performancePaymentRate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}