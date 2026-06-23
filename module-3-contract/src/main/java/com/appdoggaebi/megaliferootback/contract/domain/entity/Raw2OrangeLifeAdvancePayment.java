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
@Table(name = "RAW2_오렌지라이프_선지급")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2OrangeLifeAdvancePayment.Id.class)
public class Raw2OrangeLifeAdvancePayment {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "FC코드", length = 50)
    private String fCCode;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "CMIP")
    private Long cmip;

    @jakarta.persistence.Id
    @Column(name = "CANP")
    private Long canp;

    @jakarta.persistence.Id
    @Column(name = "회차", length = 10)
    private String installment;

    @jakarta.persistence.Id
    @Column(name = "선지급방식", length = 10)
    private String advancePayment;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 20)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "수수료")
    private Long commission;

    @jakarta.persistence.Id
    @Column(name = "성과효율재산입")
    private Long performanceRate;

    @jakarta.persistence.Id
    @Column(name = "운영수수료재산입")
    private Long operatingCommission;

    @jakarta.persistence.Id
    @Column(name = "장기고성과재산입")
    private Long performance;

    @jakarta.persistence.Id
    @Column(name = "성과효율환수")
    private Long performanceRateRefund;

    @jakarta.persistence.Id
    @Column(name = "운영수수료환수")
    private Long commissionRefund;

    @jakarta.persistence.Id
    @Column(name = "장기고성과환수")
    private Long performanceRefund;

    @jakarta.persistence.Id
    @Column(name = "임시1", length = 50)
    private String temp1;

    @jakarta.persistence.Id
    @Column(name = "임시2", length = 50)
    private String temp2;

    @jakarta.persistence.Id
    @Column(name = "임시3", length = 50)
    private String temp3;

    @jakarta.persistence.Id
    @Column(name = "임시4", length = 50)
    private String temp4;

    @jakarta.persistence.Id
    @Column(name = "임시5", length = 50)
    private String temp5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String fCCode;
        private String productCode;
        private String productName;
        private Long cmip;
        private Long canp;
        private String installment;
        private String advancePayment;
        private String contractStatus;
        private String contractDate;
        private Long commission;
        private Long performanceRate;
        private Long operatingCommission;
        private Long performance;
        private Long performanceRateRefund;
        private Long commissionRefund;
        private Long performanceRefund;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}