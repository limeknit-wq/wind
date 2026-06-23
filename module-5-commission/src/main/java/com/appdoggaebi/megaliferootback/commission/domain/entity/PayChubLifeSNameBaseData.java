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
@Table(name = "Pay_처브라이프생명_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayChubLifeSNameBaseData.Id.class)
public class PayChubLifeSNameBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "GROSS커미션율", precision = 18, scale = 4)
    private BigDecimal gROSSRate;

    @Column(name = "PP보너스율", precision = 18, scale = 4)
    private BigDecimal pPRate;

    @Column(name = "OA지급율", precision = 18, scale = 4)
    private BigDecimal oAPaymentRate;

    @Column(name = "파트너쉽지급율", precision = 18, scale = 4)
    private BigDecimal PaymentRate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}