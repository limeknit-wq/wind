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
@Table(name = "RAW2_한화생명_신계약건별업적")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HanwhaLifeNewContract.Id.class)
public class Raw2HanwhaLifeNewContract {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집자", length = 50)
    private String recruiter;

    @jakarta.persistence.Id
    @Column(name = "NCAFYC조정월초")
    private Long ncafycAdjustedMonthStart;

    @jakarta.persistence.Id
    @Column(name = "FYC모집수수료")
    private Long fycRecruitmentCommission;

    @jakarta.persistence.Id
    @Column(name = "보험료1")
    private Long premium1;

    @jakarta.persistence.Id
    @Column(name = "보험료2")
    private Long premium2;

    @jakarta.persistence.Id
    @Column(name = "PAYM_CYCL_CODE", length = 50)
    private String paymCyclCode;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "총환산월초")
    private Long totalConvertedMonthStart;

    @jakarta.persistence.Id
    @Column(name = "상품군", length = 50)
    private String productGroup;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 30)
    private String paymentCycle;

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
        private String recruiter;
        private Long ncafycAdjustedMonthStart;
        private Long fycRecruitmentCommission;
        private Long premium1;
        private Long premium2;
        private String paymCyclCode;
        private String contractDate;
        private String productName;
        private String contractorName;
        private Long totalConvertedMonthStart;
        private String productGroup;
        private String paymentCycle;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}