package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_INSURER_SURETYINS")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsINSURERSURETYINS.Id.class)
public class IsINSURERSURETYINS {

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @Column(name = "LAWINS_SDT", length = 8)
    private String lawinsSdt;

    @Column(name = "LAWINS_EDT", length = 8)
    private String lawinsEdt;

    @Column(name = "LAWINS_AMOUNT")
    private Long lawinsAmount;

    @Column(name = "LAWINS_RENEWDT", length = 8)
    private String lawinsRenewdt;

    @Column(name = "LAWINS_PREMIUM")
    private Long lawinsPremium;

    @Column(name = "PREPAY_SDT", length = 8)
    private String prepaySdt;

    @Column(name = "PREPAY_EDT", length = 8)
    private String prepayEdt;

    @Column(name = "PREPAY_AMOUNT")
    private Long prepayAmount;

    @Column(name = "PREPAY_RENEWDT", length = 8)
    private String prepayRenewdt;

    @Column(name = "PREPAY_PREMIUM")
    private Long prepayPremium;

    @Column(name = "DPSSETUP_AMT")
    private Long dpssetupAmt;

    @Column(name = "DPSSETUP_BIGO", length = 50)
    private String dpssetupBigo;

    @Column(name = "PLGSETUP_AMT1")
    private Long plgsetupAmt1;

    @Column(name = "PLGSETUP_BIGO1", length = 50)
    private String plgsetupBigo1;

    @Column(name = "PLGSETUP_AMT2")
    private Long plgsetupAmt2;

    @Column(name = "PLGSETUP_BIGO2", length = 50)
    private String plgsetupBigo2;

    @Column(name = "NOTARIAL_AMT")
    private Long notarialAmt;

    @Column(name = "SURETY_AMOUNT")
    private Long suretyAmount;

    @Column(name = "ETC_BIGO", length = 50)
    private String etcBigo;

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
        private Long seqno;
        private String isrcorpcd;
    }
}