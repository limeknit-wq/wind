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
@Table(name = "RAW2_오렌지라이프_지급")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2OrangeLifePayment.Id.class)
public class Raw2OrangeLifePayment {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집사원", length = 50)
    private String recruitEmployee;

    @jakarta.persistence.Id
    @Column(name = "수금사원", length = 50)
    private String collectionEmployee;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 50)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "납입월도", length = 50)
    private String paymentMonth;

    @jakarta.persistence.Id
    @Column(name = "납입회차", length = 50)
    private String paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 50)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "납입방법", length = 50)
    private String paymentMethod;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "보험료")
    private Long premium;

    @jakarta.persistence.Id
    @Column(name = "CMIP")
    private Long cmip;

    @jakarta.persistence.Id
    @Column(name = "CANP")
    private Long canp;

    @jakarta.persistence.Id
    @Column(name = "정산CANP")
    private Long settlementCANP;

    @jakarta.persistence.Id
    @Column(name = "보종코드", length = 50)
    private String insuranceTypeCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "모집선지급")
    private Long AdvancePayment;

    @jakarta.persistence.Id
    @Column(name = "모집1차년")
    private Long col1;

    @jakarta.persistence.Id
    @Column(name = "모집2차년")
    private Long col2;

    @jakarta.persistence.Id
    @Column(name = "모집3차년")
    private Long col3;

    @jakarta.persistence.Id
    @Column(name = "모집환수")
    private Long recruitmentRefund;

    @jakarta.persistence.Id
    @Column(name = "계약서비스")
    private Long contract;

    @jakarta.persistence.Id
    @Column(name = "장기수금수수료")
    private Long CollectionCommission;

    @jakarta.persistence.Id
    @Column(name = "수수료")
    private Long commission;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 50)
    private String insuranceType;

    @jakarta.persistence.Id
    @Column(name = "성과효율재산입")
    private Long performanceRate;

    @jakarta.persistence.Id
    @Column(name = "운영수수료재산입")
    private Long commissionAlt;

    @jakarta.persistence.Id
    @Column(name = "장기고성과재산입")
    private Long Performance;

    @jakarta.persistence.Id
    @Column(name = "성과효율환수")
    private Long performanceRateRefund;

    @jakarta.persistence.Id
    @Column(name = "운영수수료환수")
    private Long CommissionRefund;

    @jakarta.persistence.Id
    @Column(name = "장기고성과환수")
    private Long PerformanceRefund;

    @jakarta.persistence.Id
    @Column(name = "환산1차년도")
    private Long conversion1Year;

    @jakarta.persistence.Id
    @Column(name = "환산2차년도")
    private Long conversion2Year;

    @jakarta.persistence.Id
    @Column(name = "환산3차년도")
    private Long conversion3Year;

    @jakarta.persistence.Id
    @Column(name = "보종상세상태코드", length = 50)
    private String insuranceTypeDetailStatusCode;

    @jakarta.persistence.Id
    @Column(name = "계약거래코드명", length = 50)
    private String contractTransactionCodeName;

    @jakarta.persistence.Id
    @Column(name = "수수료구분", length = 50)
    private String commissionType;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String recruitEmployee;
        private String collectionEmployee;
        private String contractorName;
        private String contractDate;
        private String paymentMonth;
        private String paymentInstallment;
        private String paymentCycle;
        private String paymentMethod;
        private String contractStatus;
        private Long premium;
        private Long cmip;
        private Long canp;
        private Long settlementCANP;
        private String insuranceTypeCode;
        private String productName;
        private Long AdvancePayment;
        private Long col1;
        private Long col2;
        private Long col3;
        private Long recruitmentRefund;
        private Long contract;
        private Long CollectionCommission;
        private Long commission;
        private String insuranceType;
        private Long performanceRate;
        private Long commissionAlt;
        private Long Performance;
        private Long performanceRateRefund;
        private Long CommissionRefund;
        private Long PerformanceRefund;
        private Long conversion1Year;
        private Long conversion2Year;
        private Long conversion3Year;
        private String insuranceTypeDetailStatusCode;
        private String contractTransactionCodeName;
        private String commissionType;
    }
}