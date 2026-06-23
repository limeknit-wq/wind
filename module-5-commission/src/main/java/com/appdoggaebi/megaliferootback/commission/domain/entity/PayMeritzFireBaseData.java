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
@Table(name = "Pay_메리츠화재_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayMeritzFireBaseData.Id.class)
public class PayMeritzFireBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "장기신계약성과율", precision = 18, scale = 4)
    private BigDecimal ContractPerformanceRate;

    @Column(name = "손해율", precision = 18, scale = 4)
    private BigDecimal Rate;

    @Column(name = "비사업용성과지급율", precision = 18, scale = 4)
    private BigDecimal businessPerformancePaymentRateAlt;

    @Column(name = "사업용성과지급율", precision = 18, scale = 4)
    private BigDecimal businessPerformancePaymentRate;

    @Column(name = "일반성과금액")
    private Long PerformanceAmount;

    @Column(name = "자보1등급지급율", precision = 18, scale = 4)
    private BigDecimal col1GradePaymentRate;

    @Column(name = "자보2등급지급율", precision = 18, scale = 4)
    private BigDecimal col2GradePaymentRate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}