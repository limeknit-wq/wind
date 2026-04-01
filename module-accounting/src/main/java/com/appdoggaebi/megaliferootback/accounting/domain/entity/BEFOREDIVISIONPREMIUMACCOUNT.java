package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "BEFORE_DIVISION_PREMIUM_ACCOUNT")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BEFOREDIVISIONPREMIUMACCOUNT.Id.class)
public class BEFOREDIVISIONPREMIUMACCOUNT {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "BF_CD_REGION", length = 10)
    private String bfCdRegion;

    @Column(name = "BF_CD_DIVISION", length = 10)
    private String bfCdDivision;

    @Column(name = "BF_CD_BRANCH", length = 10)
    private String bfCdBranch;

    @Column(name = "BF_CD_COMPANY", length = 10)
    private String bfCdCompany;

    @Column(name = "LONGSHORT_GB", length = 10)
    private String longshortGb;

    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @Column(name = "NEWREC_CNT")
    private Integer newrecCnt;

    @Column(name = "NEWREC_MNP")
    private Long newrecMnp;

    @Column(name = "CONVERTP")
    private Long convertp;

    @Column(name = "ACCP_CAR")
    private Long accpCar;

    @Column(name = "LIFE213_GNR")
    private Long life213Gnr;

    @Column(name = "GNRREC_CNT")
    private Long gnrrecCnt;

    @Column(name = "S_AMOUNT")
    private Long sAmount;

    @Column(name = "M_AMOUNT")
    private Long mAmount;

    @Column(name = "U_AMOUNT")
    private Long uAmount;

    @Column(name = "E_AMOUNT")
    private Long eAmount;

    @Column(name = "RETURN_AMT")
    private Long returnAmt;

    @Column(name = "DV_PROMOTION1")
    private Long dvPromotion1;

    @Column(name = "DV_PROMOTION2")
    private Long dvPromotion2;

    @Column(name = "BR_PROMOTION1")
    private Long brPromotion1;

    @Column(name = "FP_PROMOTION1")
    private Long fpPromotion1;

    @Column(name = "PREMIUM_TOTAL")
    private Long premiumTotal;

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
        private String cdBranch;
        private Long seqno;
    }
}