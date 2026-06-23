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
@Table(name = "Pay_손해보험_기준율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayNonLifeInsuranceBaseRate.Id.class)
public class PayNonLifeInsuranceBaseRate {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "보험사", length = 50)
    private String insuranceCompany;

    @jakarta.persistence.Id
    @Column(name = "수수료명", length = 50)
    private String commissionName;

    @jakarta.persistence.Id
    @Column(name = "구분코드", length = 50)
    private String categoryCode;

    @Column(name = "기준실적", precision = 18, scale = 3)
    private BigDecimal basePerformance;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String insuranceCompany;
        private String commissionName;
        private String categoryCode;
    }
}