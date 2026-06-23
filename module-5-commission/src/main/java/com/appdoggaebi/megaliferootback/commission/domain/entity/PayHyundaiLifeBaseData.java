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
@Table(name = "Pay_현대라이프_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayHyundaiLifeBaseData.Id.class)
public class PayHyundaiLifeBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "정산성적")
    private Long settlement;

    @Column(name = "효율커미션율", precision = 18, scale = 4)
    private BigDecimal RateRate;

    @Column(name = "보장성우대율", precision = 18, scale = 4)
    private BigDecimal Rate;

    @Column(name = "임차지원율", precision = 18, scale = 4)
    private BigDecimal Rate2;

    @Column(name = "운영지원율", precision = 18, scale = 4)
    private BigDecimal Rate3;

    @Column(name = "효율커미션율_분급", precision = 18, scale = 4)
    private BigDecimal RateRate2;

    @Column(name = "보장성우대율_분급", precision = 18, scale = 4)
    private BigDecimal Rate4;

    @Column(name = "임차지원율_분급", precision = 18, scale = 4)
    private BigDecimal Rate5;

    @Column(name = "운영지원율_분급", precision = 18, scale = 4)
    private BigDecimal Rate6;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}