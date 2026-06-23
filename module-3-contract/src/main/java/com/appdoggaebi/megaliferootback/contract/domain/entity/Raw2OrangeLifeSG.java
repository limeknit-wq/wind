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
@Table(name = "RAW2_오렌지라이프_신규")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2OrangeLifeSG.Id.class)
public class Raw2OrangeLifeSG {

    @jakarta.persistence.Id
    @Column(name = "마감일자", length = 10)
    private String closingDateValue;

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
    @Column(name = "모집환수")
    private Long recruitmentRefund;

    @jakarta.persistence.Id
    @Column(name = "계약서비스")
    private Long contract;

    @jakarta.persistence.Id
    @Column(name = "수수료")
    private Long commission;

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
        private String closingDateValue;
        private String policyNumber;
        private String recruitEmployee;
        private String collectionEmployee;
        private String contractorName;
        private String contractDate;
        private String paymentMonth;
        private String paymentInstallment;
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
        private Long recruitmentRefund;
        private Long contract;
        private Long commission;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}