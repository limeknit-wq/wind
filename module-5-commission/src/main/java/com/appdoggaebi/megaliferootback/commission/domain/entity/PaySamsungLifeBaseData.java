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
@Table(name = "Pay_삼성생명_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PaySamsungLifeBaseData.Id.class)
public class PaySamsungLifeBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "입주구분", length = 20)
    private String categoryAlt;

    @Column(name = "영업차월")
    private Integer colUnnamed;

    @Column(name = "월납월초")
    private Long colUnnamed2;

    @Column(name = "TP")
    private Long tp;

    @Column(name = "TP월납")
    private Long tP;

    @Column(name = "유지율", precision = 18, scale = 4)
    private BigDecimal maintenanceRate;

    @Column(name = "GA등급", length = 5)
    private String gAGrade;

    @Column(name = "PC지급율", precision = 18, scale = 4)
    private BigDecimal pCPaymentRate;

    @Column(name = "유지가삭감율", precision = 18, scale = 4)
    private BigDecimal maintenanceRate2;

    @Column(name = "OR지급율", precision = 18, scale = 4)
    private BigDecimal oRPaymentRate;

    @Column(name = "성과커미션지급율", precision = 18, scale = 4)
    private BigDecimal performancePaymentRate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}