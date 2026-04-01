package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "BR_BRANCH_PROMOTION_ACCOUNT")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BrBRANCHPROMOTIONACCOUNT.Id.class)
public class BrBRANCHPROMOTIONACCOUNT {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_REGION", length = 10)
    private String cdRegion;

    @jakarta.persistence.Id
    @Column(name = "CD_DIVISION", length = 10)
    private String cdDivision;

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @jakarta.persistence.Id
    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "PREMIUM_GB", length = 10)
    private String premiumGb;

    @Column(name = "NEWREC_CNT")
    private Integer newrecCnt;

    @Column(name = "NEWREC_MNP")
    private Long newrecMnp;

    @Column(name = "DV_PROMOTION1")
    private Long dvPromotion1;

    @Column(name = "DV_PROMOTION2")
    private Long dvPromotion2;

    @Column(name = "BR_PROMOTION1")
    private Long brPromotion1;

    @Column(name = "FP_PROMOTION1")
    private Long fpPromotion1;

    @Column(name = "BF_PREMIUM_TOTAL")
    private Long bfPremiumTotal;

    @Column(name = "PAY_RATE", precision = 10, scale = 4)
    private BigDecimal payRate;

    @Column(name = "BF_DEDUCT_AMOUNT")
    private Long bfDeductAmount;

    @Column(name = "TAXBASE_AMOUNT")
    private Long taxbaseAmount;

    @Column(name = "TAX_RATE", precision = 10, scale = 4)
    private BigDecimal taxRate;

    @Column(name = "TAX_AMOUNT")
    private Long taxAmount;

    @Column(name = "AF_PREMIUM_AMOUNT")
    private Long afPremiumAmount;

    @Column(name = "AF_DEDUCT_AMOUNT")
    private Long afDeductAmount;

    @Column(name = "SEND_AMOUNT")
    private Long sendAmount;

    @Column(name = "YN_CLOSE", length = 1)
    private String ynClose;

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
        private String cdRegion;
        private String cdDivision;
        private String cdBranch;
        private String cdCompany;
        private String isrcorpcd;
        private String premiumGb;
    }
}