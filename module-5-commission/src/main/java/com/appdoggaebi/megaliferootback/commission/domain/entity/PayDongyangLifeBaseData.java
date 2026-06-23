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
@Table(name = "Pay_동양생명_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayDongyangLifeBaseData.Id.class)
public class PayDongyangLifeBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "성과지급율", precision = 18, scale = 4)
    private BigDecimal performancePaymentRate;

    @Column(name = "임차지원율", precision = 18, scale = 4)
    private BigDecimal Rate;

    @Column(name = "가삭감", precision = 18, scale = 4)
    private BigDecimal colUnnamed;

    @Column(name = "운영지원율", precision = 18, scale = 4)
    private BigDecimal Rate2;

    @Column(name = "성과수수료", precision = 18, scale = 4)
    private BigDecimal performanceCommission;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}