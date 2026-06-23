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
@Table(name = "RAW2_흥국생명_효율가산")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HeungkukLifeHRateGS.Id.class)
public class Raw2HeungkukLifeHRateGS {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "계약번호", length = 50)
    private String contractNumber;

    @jakarta.persistence.Id
    @Column(name = "모집사번", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "수금사번", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "당월효율가산수수료")
    private Long currentMonthRateCommission;

    @jakarta.persistence.Id
    @Column(name = "당월환수효율가산수수료")
    private Long currentMonthRefundRateCommission;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "낸회차")
    private Long Installment;

    @jakarta.persistence.Id
    @Column(name = "납입주기")
    private Long paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "월납환산보험료")
    private Long ConvertedPremium;

    @jakarta.persistence.Id
    @Column(name = "초회성적")
    private Long colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 50)
    private String insuranceType;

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
        private String contractNumber;
        private String colUnnamed;
        private String colUnnamed2;
        private Long currentMonthRateCommission;
        private Long currentMonthRefundRateCommission;
        private String contractStatus;
        private String contractDate;
        private Long Installment;
        private Long paymentCycle;
        private Long ConvertedPremium;
        private Long colUnnamed3;
        private String productName;
        private String insuranceType;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}