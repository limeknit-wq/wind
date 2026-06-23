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
@Table(name = "Pay_롯데손보_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayLotteNonLifeBaseData.Id.class)
public class PayLotteNonLifeBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "자동차손해율", precision = 18, scale = 4)
    private BigDecimal autoRate;

    @Column(name = "일반성과수당")
    private Long Performance;

    @Column(name = "장기연금성과율", precision = 18, scale = 4)
    private BigDecimal PerformanceRate;

    @Column(name = "자동차성과지급율", precision = 18, scale = 4)
    private BigDecimal autoPerformancePaymentRate;

    @Column(name = "자동차성과지급액")
    private Long autoPerformancePaymentAmount;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}