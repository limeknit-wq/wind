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
@Table(name = "RAW2_AIA생명_계약건별증번")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2AiaLifeContractPerCasePolicyNumber.Id.class)
public class Raw2AiaLifeContractPerCasePolicyNumber {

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
    @Column(name = "보종코드", length = 50)
    private String insuranceTypeCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "상태", length = 50)
    private String status;

    @jakarta.persistence.Id
    @Column(name = "납입방법", length = 50)
    private String paymentMethod;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 50)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "납입월도", length = 50)
    private String paymentMonth;

    @jakarta.persistence.Id
    @Column(name = "보험료")
    private Long premium;

    @jakarta.persistence.Id
    @Column(name = "환산보험료")
    private Long convertedPremium;

    @jakarta.persistence.Id
    @Column(name = "금액")
    private Long amount;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Long paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "선지급유무", length = 50)
    private String advancePayment;

    @jakarta.persistence.Id
    @Column(name = "LOCKIN", length = 50)
    private String lockin;

    @jakarta.persistence.Id
    @Column(name = "실적수수료")
    private Long performance2Commission;

    @jakarta.persistence.Id
    @Column(name = "이관", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "지급유무", length = 50)
    private String payment;

    @jakarta.persistence.Id
    @Column(name = "종류", length = 50)
    private String kind;

    @jakarta.persistence.Id
    @Column(name = "홀딩", length = 50)
    private String colUnnamed2;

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
        private String recruitEmployee;
        private String collectionEmployee;
        private String insuranceTypeCode;
        private String productName;
        private String contractorName;
        private String status;
        private String paymentMethod;
        private String contractDate;
        private String paymentMonth;
        private Long premium;
        private Long convertedPremium;
        private Long amount;
        private Long paymentInstallment;
        private String advancePayment;
        private String lockin;
        private Long performance2Commission;
        private String colUnnamed;
        private String payment;
        private String kind;
        private String colUnnamed2;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}