package com.appdoggaebi.megaliferootback.contract.domain.entity;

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

@Entity
@Table(name = "RAW2_ABL생명_정산성적")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2AblLifeSettlementSJ.Id.class)
public class Raw2AblLifeSettlementSJ {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "모집사원코드", length = 50)
    private String recruitEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "수금사원코드", length = 50)
    private String collectionEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "환수사유", length = 50)
    private String refund;

    @jakarta.persistence.Id
    @Column(name = "증번", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "납입유형", length = 50)
    private String Type;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 50)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "수수료1회")
    private Long commission1;

    @jakarta.persistence.Id
    @Column(name = "정산성적")
    private Long settlement;

    @jakarta.persistence.Id
    @Column(name = "초년도환산변액")
    private Long YearConversion;

    @jakarta.persistence.Id
    @Column(name = "초년도환산종신")
    private Long YearConversion2;

    @jakarta.persistence.Id
    @Column(name = "초년도환산기타")
    private Long YearConversionEtc;

    @jakarta.persistence.Id
    @Column(name = "유지회차")
    private Integer maintenanceInstallment;

    @jakarta.persistence.Id
    @Column(name = "환수시기준회차")
    private Integer refundStandardInstallment;

    @jakarta.persistence.Id
    @Column(name = "환산지급율변액", length = 50)
    private String conversionPaymentRate;

    @jakarta.persistence.Id
    @Column(name = "환산지급율종신", length = 50)
    private String conversionPaymentRate2;

    @jakarta.persistence.Id
    @Column(name = "환산지급율기타", length = 50)
    private String conversionPaymentRateEtc;

    @jakarta.persistence.Id
    @Column(name = "유지지표지급율", length = 50)
    private String maintenancePaymentRate;

    @jakarta.persistence.Id
    @Column(name = "성과지급율201412이전", length = 50)
    private String performancePaymentRate201412;

    @jakarta.persistence.Id
    @Column(name = "성과수수료")
    private Long performanceCommission;

    @jakarta.persistence.Id
    @Column(name = "정산월초")
    private Long settlementMonthPremium;

    @jakarta.persistence.Id
    @Column(name = "상품분류", length = 50)
    private String productClassification;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 50)
    private String insuranceType;

    @jakarta.persistence.Id
    @Column(name = "초년도환산비보장")
    private Long YearConversion3;

    @jakarta.persistence.Id
    @Column(name = "초년도환산보장")
    private Long YearConversion4;

    @jakarta.persistence.Id
    @Column(name = "생산성수수료")
    private Long Commission;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String recruitEmployeeCode;
        private String collectionEmployeeCode;
        private String refund;
        private String policyNumber;
        private String Type;
        private String contractDate;
        private Long totalPremium;
        private Long commission1;
        private Long settlement;
        private Long YearConversion;
        private Long YearConversion2;
        private Long YearConversionEtc;
        private Integer maintenanceInstallment;
        private Integer refundStandardInstallment;
        private String conversionPaymentRate;
        private String conversionPaymentRate2;
        private String conversionPaymentRateEtc;
        private String maintenancePaymentRate;
        private String performancePaymentRate201412;
        private Long performanceCommission;
        private Long settlementMonthPremium;
        private String productClassification;
        private String insuranceType;
        private Long YearConversion3;
        private Long YearConversion4;
        private Long Commission;
    }
}