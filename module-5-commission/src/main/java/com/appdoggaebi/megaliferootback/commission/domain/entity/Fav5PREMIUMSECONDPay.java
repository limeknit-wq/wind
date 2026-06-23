package com.appdoggaebi.megaliferootback.commission.domain.entity;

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
import java.time.LocalDateTime;

@Entity
@Table(name = "FAV5_PREMIUM_SECOND_PAY")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav5PREMIUMSECONDPay.Id.class)
public class Fav5PREMIUMSECONDPay {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "NM_KORNAME", length = 30)
    private String nmKorname;

    @Column(name = "NO_RES", length = 13)
    private String noRes;

    @Column(name = "ACC_AMOUNT")
    private Long accAmount;

    @Column(name = "ACC_TAX")
    private Long accTax;

    @Column(name = "ADD_NOTAX")
    private Long addNotax;

    @Column(name = "SND_AMOUNT")
    private Long sndAmount;

    @Column(name = "RISKSUF_AMOUNT")
    private Long risksufAmount;

    @Column(name = "RISKSUF_TAX")
    private Long risksufTax;

    @Column(name = "ADD_AMOUNT")
    private Long addAmount;

    @Column(name = "ADD_TAX")
    private Long addTax;

    @Column(name = "GOD_AMOUNT")
    private Long godAmount;

    @Column(name = "GOD_TAX")
    private Long godTax;

    @Column(name = "BRGOD_AMOUNT")
    private Long brgodAmount;

    @Column(name = "BRGOD_TAX")
    private Long brgodTax;

    @Column(name = "TOT_AMOUNT")
    private Long totAmount;

    @Column(name = "BIGODESC", length = 100)
    private String bigodesc;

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
        private String cdBranch;
        private String noEmp;
    }
}