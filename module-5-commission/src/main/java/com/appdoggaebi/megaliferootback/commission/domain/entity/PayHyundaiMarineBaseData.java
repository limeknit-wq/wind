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
@Table(name = "Pay_현대해상_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayHyundaiMarineBaseData.Id.class)
public class PayHyundaiMarineBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "전문자동차성과액")
    private Long SmsPerformance;

    @Column(name = "일반보험성과액")
    private Long InsurancePerformance;

    @Column(name = "자동차성과지급율", precision = 18, scale = 6)
    private BigDecimal autoPerformancePaymentRate;

    @Column(name = "대출수당액")
    private Long colUnnamed;

    @Column(name = "DM발송비공제액")
    private Long dMDeductionAmount;

    @Column(name = "자동차구상권공제액")
    private Long autoDeductionAmount;

    @Column(name = "미수금액")
    private Long Amount;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}