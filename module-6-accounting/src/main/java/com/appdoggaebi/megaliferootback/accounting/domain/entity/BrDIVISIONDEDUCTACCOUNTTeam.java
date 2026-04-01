package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "BR_DIVISION_DEDUCT_ACCOUNT_TEAM")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BrDIVISIONDEDUCTACCOUNTTeam.Id.class)
public class BrDIVISIONDEDUCTACCOUNTTeam {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_DIVISION", length = 10)
    private String cdDivision;

    @jakarta.persistence.Id
    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @jakarta.persistence.Id
    @Column(name = "CD_TEAM", length = 10)
    private String cdTeam;

    @jakarta.persistence.Id
    @Column(name = "LONGSHORT_GB", length = 10)
    private String longshortGb;

    @jakarta.persistence.Id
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
        private String cdDivision;
        private String cdCompany;
        private String cdTeam;
        private String longshortGb;
        private String isrcorpcd;
    }
}