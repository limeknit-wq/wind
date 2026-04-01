package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "BR_DIVIEDPAY_TARGET_ROWDATA")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BrDIVIEDPAYTARGETROWDATA.Id.class)
public class BrDIVIEDPAYTARGETROWDATA {

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "CONTACTNO", length = 20)
    private String contactno;

    @Column(name = "S_PAYYYMM", length = 6)
    private String sPayyymm;

    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "NM_KORNAME", length = 30)
    private String nmKorname;

    @Column(name = "CONTACTDT", length = 8)
    private String contactdt;

    @Column(name = "BOJONG_CODE", length = 10)
    private String bojongCode;

    @Column(name = "PAIDMETHOD", length = 10)
    private String paidmethod;

    @Column(name = "INSURANCEFEE")
    private Long insurancefee;

    @Column(name = "CONVERTFEE")
    private Long convertfee;

    @Column(name = "PREMIUM_TOTAL")
    private Long premiumTotal;

    @Column(name = "YN_TARGET", length = 1)
    private String ynTarget;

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
        private String isrcorpcd;
        private String contactno;
    }
}