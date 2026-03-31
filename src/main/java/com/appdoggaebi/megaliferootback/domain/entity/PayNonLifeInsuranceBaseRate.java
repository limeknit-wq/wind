package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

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
    @Column(name = "마감일자", length = 10)
    private String closingDate;

    @jakarta.persistence.Id
    @Column(name = "제휴사", length = 20)
    private String partnerCompany;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "제휴사", insertable = false, updatable = false)
    private InsuranceCompanyCode insuranceCompany;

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
        private String closingDate;
        private String partnerCompany;
        private String commissionName;
        private String categoryCode;
    }
}
