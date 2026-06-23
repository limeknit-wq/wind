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
@Table(name = "Pay_KB생명_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayKbLifeBaseData.Id.class)
public class PayKbLifeBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "운영수수료성적")
    private Long Commission;

    @Column(name = "성과율", precision = 18, scale = 4)
    private BigDecimal performanceRate;

    @Column(name = "가삭감율", precision = 18, scale = 4)
    private BigDecimal Rate;

    @Column(name = "임차율", precision = 18, scale = 4)
    private BigDecimal Rate2;

    @Column(name = "보장성우대지급율_201604이전", precision = 18, scale = 4)
    private BigDecimal PaymentRate_201604;

    @Column(name = "보장성우대지급율_201605이후", precision = 18, scale = 4)
    private BigDecimal PaymentRate_201605;

    @Column(name = "OA지급율", precision = 18, scale = 4)
    private BigDecimal oAPaymentRate;

    @Column(name = "OA가삭감율", precision = 18, scale = 4)
    private BigDecimal oARate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}