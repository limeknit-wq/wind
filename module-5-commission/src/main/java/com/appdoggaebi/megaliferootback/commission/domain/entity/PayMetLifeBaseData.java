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
@Table(name = "Pay_메트라이프_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayMetLifeBaseData.Id.class)
public class PayMetLifeBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "장기운영PC지급액")
    private Long PCPaymentAmount;

    @Column(name = "환산SC3개월")
    private Long conversionSC3;

    @Column(name = "환산SC6개월")
    private Long conversionSC6;

    @Column(name = "기준유지율", precision = 18, scale = 4)
    private BigDecimal standardMaintenanceRate;

    @Column(name = "IQA18회", precision = 18, scale = 4)
    private BigDecimal iQA18;

    @Column(name = "직전3개월통산", precision = 18, scale = 4)
    private BigDecimal col3;

    @Column(name = "기준유지율초과", precision = 18, scale = 4)
    private BigDecimal standardMaintenanceRate2;

    @Column(name = "PB1지급율", precision = 18, scale = 4)
    private BigDecimal pB1PaymentRate;

    @Column(name = "PB2지급율", precision = 18, scale = 4)
    private BigDecimal pB2PaymentRate;

    @Column(name = "OA1지급율", precision = 18, scale = 4)
    private BigDecimal oA1PaymentRate;

    @Column(name = "OA2지급율", precision = 18, scale = 4)
    private BigDecimal oA2PaymentRate;

    @Column(name = "PC1지급율", precision = 18, scale = 4)
    private BigDecimal pC1PaymentRate;

    @Column(name = "PC2지급율", precision = 18, scale = 4)
    private BigDecimal pC2PaymentRate;

    @Column(name = "PC3지급율", precision = 18, scale = 4)
    private BigDecimal pC3PaymentRate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}