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
@Table(name = "Pay_신한생명_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayShinhanLifeBaseData.Id.class)
public class PayShinhanLifeBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "성과율", precision = 18, scale = 4)
    private BigDecimal performanceRate;

    @Column(name = "성과보장율", precision = 18, scale = 4)
    private BigDecimal performanceRate2;

    @Column(name = "생산성율", precision = 18, scale = 4)
    private BigDecimal Rate;

    @Column(name = "고능률율", precision = 18, scale = 4)
    private BigDecimal Rate2;

    @Column(name = "임차지원율", precision = 18, scale = 4)
    private BigDecimal Rate3;

    @Column(name = "인력지원비")
    private Long colUnnamed;

    @Column(name = "완전판매지원비")
    private Long Sales;

    @Column(name = "생산성유지율", precision = 18, scale = 4)
    private BigDecimal maintenanceRateAlt;

    @Column(name = "파트너지급율", precision = 18, scale = 4)
    private BigDecimal PaymentRate;

    @Column(name = "보장성점유율", precision = 18, scale = 4)
    private BigDecimal Rate4;

    @Column(name = "유지율우대", precision = 18, scale = 4)
    private BigDecimal maintenanceRate;

    @Column(name = "전월유지율", precision = 18, scale = 4)
    private BigDecimal previousMonthMaintenanceRate;

    @Column(name = "GA법인환수율", precision = 18, scale = 4)
    private BigDecimal gARefundRate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}