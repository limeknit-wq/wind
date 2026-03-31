package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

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
    @Column(name = "마감일자", length = 10)
    private String closingDate;

    @jakarta.persistence.Id
    @Column(name = "일련번호", columnDefinition = "char(18)")
    private String serialNumber;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "모집자", length = 50)
    private String recruiter;

    @Column(name = "NCAFYC조정월초")
    private Long ncaFycAdjustedMonthStart;

    @Column(name = "FYC모집수수료")
    private Long fycRecruitCommission;

    @Column(name = "보험료1")
    private Long premium1;

    @Column(name = "보험료2")
    private Long premium2;

    @Column(name = "PAYM_CYCL_CODE", length = 50)
    private String paymCyclCode;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @Column(name = "총환산월초")
    private Long totalConvertedMonthStart;

    @Column(name = "임시1", length = 50)
    private String temp1;

    @Column(name = "임시2", length = 50)
    private String temp2;

    @Column(name = "임시3", length = 50)
    private String temp3;

    @Column(name = "임시4", length = 50)
    private String temp4;

    @Column(name = "임시5", length = 50)
    private String temp5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closingDate;
        private String serialNumber;
    }
}
