package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "BEFORE_DIVISION_DEDUCT_ACCOUNT")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BEFOREDIVISIONDEDUCTACCOUNT.Id.class)
public class BEFOREDIVISIONDEDUCTACCOUNT {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "BF_CD_DIVISION", length = 10)
    private String bfCdDivision;

    @Column(name = "BF_CD_COMPANY", length = 10)
    private String bfCdCompany;

    @Column(name = "LONGSHORT_GB", length = 10)
    private String longshortGb;

    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @Column(name = "DEDUCT_AMT01")
    private Long deductAmt01;

    @Column(name = "DEDUCT_AMT02")
    private Long deductAmt02;

    @Column(name = "DEDUCT_AMT03")
    private Long deductAmt03;

    @Column(name = "DEDUCT_AMT04")
    private Long deductAmt04;

    @Column(name = "DEDUCT_AMT05")
    private Long deductAmt05;

    @Column(name = "DEDUCT_AMT06")
    private Long deductAmt06;

    @Column(name = "DEDUCT_TAX")
    private Long deductTax;

    @Column(name = "SEND_AMOUNT")
    private Long sendAmount;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String accyymm;
        private String cdCompany;
        private Long seqno;
    }
}