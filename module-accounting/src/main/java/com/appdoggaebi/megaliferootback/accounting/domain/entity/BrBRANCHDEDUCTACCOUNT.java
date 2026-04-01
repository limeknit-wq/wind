package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "BR_BRANCH_DEDUCT_ACCOUNT")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BrBRANCHDEDUCTACCOUNT.Id.class)
public class BrBRANCHDEDUCTACCOUNT {

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "PREMIUM_GB", length = 10)
    private String premiumGb;

    @Column(name = "CD_REGION", length = 10)
    private String cdRegion;

    @Column(name = "CD_DIVISION", length = 10)
    private String cdDivision;

    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @Column(name = "DEDUCT_NAME", length = 30)
    private String deductName;

    @Column(name = "DEDUCT_AMOUNT")
    private Long deductAmount;

    @Column(name = "TAX_YN", length = 1)
    private String taxYn;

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
        private String accyymm;
        private String cdBranch;
        private String isrcorpcd;
        private String premiumGb;
    }
}