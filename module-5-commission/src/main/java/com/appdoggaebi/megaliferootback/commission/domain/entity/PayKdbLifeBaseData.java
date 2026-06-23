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
@Table(name = "Pay_KDB생명_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayKdbLifeBaseData.Id.class)
public class PayKdbLifeBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "정산성적")
    private Long settlement;

    @Column(name = "성과지급율", precision = 18, scale = 4)
    private BigDecimal performancePaymentRate;

    @Column(name = "OV지급율", precision = 18, scale = 4)
    private BigDecimal oVPaymentRate;

    @Column(name = "유지보너스지급율", precision = 18, scale = 4)
    private BigDecimal maintenancePaymentRate;

    @Column(name = "OA지급율", precision = 18, scale = 4)
    private BigDecimal oAPaymentRate;

    @Column(name = "시책부속지급율", precision = 18, scale = 4)
    private BigDecimal PaymentRate;

    @Column(name = "보장성판매율", precision = 18, scale = 4)
    private BigDecimal SalesRate;

    @Column(name = "환수성과율", precision = 18, scale = 4)
    private BigDecimal refundPerformanceRate;

    @Column(name = "사무지원율", precision = 18, scale = 4)
    private BigDecimal Rate;

    @Column(name = "환산월초지급율", precision = 18, scale = 4)
    private BigDecimal conversionPaymentRate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}