package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FP_LONGPREMIUM_ACCOUNT")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FpLONGPREMIUMACCOUNT.Id.class)
public class FpLONGPREMIUMACCOUNT {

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
    @Column(name = "CD_TEAM", length = 10)
    private String cdTeam;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "LONGSHORT_GB", length = 10)
    private String longshortGb;

    @Column(name = "NM_KORNAME", length = 30)
    private String nmKorname;

    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @Column(name = "NM_REGION", length = 30)
    private String nmRegion;

    @Column(name = "NM_DIVISION", length = 30)
    private String nmDivision;

    @Column(name = "NM_BRANCH", length = 50)
    private String nmBranch;

    @Column(name = "NM_TEAM", length = 50)
    private String nmTeam;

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
    private Integer gnrrecCnt;

    @Column(name = "M_AMOUNT")
    private Long mAmount;

    @Column(name = "U_AMOUNT")
    private Long uAmount;

    @Column(name = "S_AMOUNT")
    private Long sAmount;

    @Column(name = "E_AMOUNT")
    private Long eAmount;

    @Column(name = "RETURN_AMOUNT")
    private Long returnAmount;

    @Column(name = "DV_PROMOTION1")
    private Long dvPromotion1;

    @Column(name = "BR_PROMOTION1")
    private Long brPromotion1;

    @Column(name = "FP_PROMOTION1")
    private Long fpPromotion1;

    @Column(name = "BF_PREMIUM_TOTAL")
    private Long bfPremiumTotal;

    @Column(name = "BF_DEDUCT_AMOUNT")
    private Long bfDeductAmount;

    @Column(name = "TAXBASE_AMOUNT")
    private Long taxbaseAmount;

    @Column(name = "TAX_AMOUNT")
    private Long taxAmount;

    @Column(name = "AF_PREMIUM_AMOUNT")
    private Long afPremiumAmount;

    @Column(name = "AF_DEDUCT_AMOUNT")
    private Long afDeductAmount;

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
        private String cdRegion;
        private String cdDivision;
        private String cdBranch;
        private String cdTeam;
        private String noEmp;
        private String isrcorpcd;
        private String longshortGb;
    }
}