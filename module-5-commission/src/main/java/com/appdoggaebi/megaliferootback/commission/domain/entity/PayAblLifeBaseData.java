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
@Table(name = "Pay_ABL생명_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayAblLifeBaseData.Id.class)
public class PayAblLifeBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "사무지원성적")
    private Long colUnnamed;

    @Column(name = "성과지급율", precision = 18, scale = 4)
    private BigDecimal performancePaymentRate;

    @Column(name = "성과가산율", precision = 18, scale = 4)
    private BigDecimal performanceRate;

    @Column(name = "사무지원율", precision = 18, scale = 4)
    private BigDecimal Rate;

    @Column(name = "유지율보너스", precision = 18, scale = 4)
    private BigDecimal maintenanceRate;

    @Column(name = "효율지급율", precision = 18, scale = 4)
    private BigDecimal RatePaymentRate;

    @Column(name = "OV율_개정전", precision = 18, scale = 4)
    private BigDecimal oVRate;

    @Column(name = "OV율_보장성", precision = 18, scale = 4)
    private BigDecimal oVRate2;

    @Column(name = "OV율_보장성외", precision = 18, scale = 4)
    private BigDecimal oVRate3;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}