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
@Table(name = "Pay_푸르덴셜생명_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayPrudentialLifeBaseData.Id.class)
public class PayPrudentialLifeBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "PB지급율", precision = 18, scale = 4)
    private BigDecimal pBPaymentRate;

    @Column(name = "PI지급율", precision = 18, scale = 4)
    private BigDecimal pIPaymentRate;

    @Column(name = "OA지급율", precision = 18, scale = 4)
    private BigDecimal oAPaymentRate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}