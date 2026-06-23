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
@Table(name = "Pay_PCA생명_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayPcaLifeBaseData.Id.class)
public class PayPcaLifeBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "GI업적지급율", precision = 18, scale = 3)
    private BigDecimal gIPaymentRate;

    @Column(name = "ISI지급율", precision = 18, scale = 3)
    private BigDecimal iSIPaymentRate;

    @Column(name = "GAI지급율", precision = 18, scale = 3)
    private BigDecimal gAIPaymentRate;

    @Column(name = "GAI추가지급율", precision = 18, scale = 3)
    private BigDecimal gAIPaymentRate2;

    @Column(name = "PB2지급율", precision = 18, scale = 3)
    private BigDecimal pB2PaymentRate;

    @Column(name = "PB2추가지급율", precision = 18, scale = 3)
    private BigDecimal pB2PaymentRate2;

    @Column(name = "PMB지급율", precision = 18, scale = 3)
    private BigDecimal pMBPaymentRate;

    @Column(name = "PMB추가지급율", precision = 18, scale = 3)
    private BigDecimal pMBPaymentRate2;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}