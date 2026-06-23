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
@Table(name = "Pay_오렌지라이프_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayOrangeLifeBaseData.Id.class)
public class PayOrangeLifeBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "계약서비스율", precision = 18, scale = 4)
    private BigDecimal contractRate;

    @Column(name = "생산성유지율", precision = 18, scale = 4)
    private BigDecimal MaintenanceRate;

    @Column(name = "운영수수료율", precision = 18, scale = 4)
    private BigDecimal CommissionRate;

    @Column(name = "장기고성과율", precision = 18, scale = 4)
    private BigDecimal PerformanceRate;

    @Column(name = "장기우대_유지지급율", precision = 18, scale = 4)
    private BigDecimal MaintenancePaymentRate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}