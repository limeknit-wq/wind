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
@Table(name = "Pay_삼성화재_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PaySamsungFireBaseData.Id.class)
public class PaySamsungFireBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "장기수금성과금액")
    private Long PerformanceAmount;

    @Column(name = "일반성과금액")
    private Long PerformanceAmount2;

    @Column(name = "대출커미션금액")
    private Long Amount;

    @Column(name = "자동차성과지급율", precision = 18, scale = 4)
    private BigDecimal autoPerformancePaymentRate;

    @Column(name = "유지율가감", precision = 18, scale = 4)
    private BigDecimal maintenanceRate;

    @Column(name = "자동차사업용성과지급율", precision = 18, scale = 4)
    private BigDecimal autoBusinessPerformancePaymentRate;

    @Column(name = "자동차비사업용성과지급율", precision = 18, scale = 4)
    private BigDecimal autoBusinessPerformancePaymentRate2;

    @Column(name = "자동차성과인센티브지급율", precision = 18, scale = 4)
    private BigDecimal autoPerformancePaymentRate2;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}