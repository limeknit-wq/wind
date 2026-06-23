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
@Table(name = "RAW2_카디프생명_성과")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2CardifLifePerformance.Id.class)
public class Raw2CardifLifePerformance {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "채널구분", length = 50)
    private String channelType;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "보험료납입일자", length = 10)
    private String premiumPaymentDate;

    @jakarta.persistence.Id
    @Column(name = "납입보험료")
    private Long paidPremium;

    @jakarta.persistence.Id
    @Column(name = "납입방법", length = 50)
    private String paymentMethod;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Long installment;

    @jakarta.persistence.Id
    @Column(name = "수수료구분", length = 10)
    private String commissionType;

    @jakarta.persistence.Id
    @Column(name = "파트너코드", length = 20)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "모집자코드", length = 20)
    private String recruiterCode;

    @jakarta.persistence.Id
    @Column(name = "모집자명", length = 50)
    private String recruiterName;

    @jakarta.persistence.Id
    @Column(name = "보험료납입기간", length = 10)
    private String premium;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 20)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "피보험자연령", length = 10)
    private String insured;

    @jakarta.persistence.Id
    @Column(name = "모집수수료")
    private Long Commission;

    @jakarta.persistence.Id
    @Column(name = "보너스수수료")
    private Long Commission2;

    @jakarta.persistence.Id
    @Column(name = "수수료합계")
    private Long commissionTotal;

    @jakarta.persistence.Id
    @Column(name = "상태", length = 50)
    private String status;

    @jakarta.persistence.Id
    @Column(name = "상품보종", length = 50)
    private String productInsuranceType;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String channelType;
        private String productCode;
        private String policyNumber;
        private String contractDate;
        private String premiumPaymentDate;
        private Long paidPremium;
        private String paymentMethod;
        private String contractStatus;
        private Long installment;
        private String commissionType;
        private String Code;
        private String recruiterCode;
        private String recruiterName;
        private String premium;
        private String subBranchCode;
        private String insured;
        private Long Commission;
        private Long Commission2;
        private Long commissionTotal;
        private String status;
        private String productInsuranceType;
    }
}