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
@Table(name = "Pay_교보생명_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayKyoboLifeBaseData.Id.class)
public class PayKyoboLifeBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "DGAP")
    private Long dgap;

    @Column(name = "신계약성과율", precision = 18, scale = 4)
    private BigDecimal ContractPerformanceRate;

    @Column(name = "퀄리티이전율", precision = 18, scale = 4)
    private BigDecimal Rate;

    @Column(name = "퀄리티율", precision = 18, scale = 4)
    private BigDecimal Rate2;

    @Column(name = "오버라이딩율", precision = 18, scale = 4)
    private BigDecimal Rate3;

    @Column(name = "사무지원율", precision = 18, scale = 4)
    private BigDecimal Rate4;

    @Column(name = "무효해지성과환수율", precision = 18, scale = 4)
    private BigDecimal PerformanceRefundRate;

    @Column(name = "무효해지RO환수율", precision = 18, scale = 4)
    private BigDecimal RORefundRate;

    @Column(name = "운영커미션지급율", precision = 18, scale = 4)
    private BigDecimal PaymentRate;

    @Column(name = "운영커미션가삭감율", precision = 18, scale = 4)
    private BigDecimal Rate5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}