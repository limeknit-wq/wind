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
@Table(name = "FAV5_PREMIUM_RETURNDATA_LONGSHORT")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav5PREMIUMRETURNDATALONGSHORT.Id.class)
public class Fav5PREMIUMRETURNDATALONGSHORT {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "LONGSHORT_GB", length = 10)
    private String longshortGb;

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @jakarta.persistence.Id
    @Column(name = "CONTACTNO", length = 20)
    private String contactno;

    @jakarta.persistence.Id
    @Column(name = "PAIDTIMES")
    private Integer paidtimes;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "CONTRACT_GB", length = 10)
    private String contractGb;

    @Column(name = "NM_KORNAME", length = 30)
    private String nmKorname;

    @Column(name = "DT_CONTRACT", length = 8)
    private String dtContract;

    @Column(name = "PAY_METHOD", length = 10)
    private String payMethod;

    @Column(name = "INSUR_NAME", length = 100)
    private String insurName;

    @Column(name = "BOJONG_CODE", length = 10)
    private String bojongCode;

    @Column(name = "MON_PREMIUM")
    private Long monPremium;

    @Column(name = "RETURN_CVTP")
    private Long returnCvtp;

    @Column(name = "ISR_RETURN")
    private Long isrReturn;

    @Column(name = "BEFORPAY_TOTAL")
    private Long beforpayTotal;

    @Column(name = "CD_PAYTYPE", length = 20)
    private String cdPaytype;

    @Column(name = "CD_PAYTYPEV4", length = 20)
    private String cdPaytypev4;

    @Column(name = "YN_TARGET", length = 1)
    private String ynTarget;

    @Column(name = "YN_TARGETV4", length = 1)
    private String ynTargetv4;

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
        private String longshortGb;
        private String isrcorpcd;
        private String cdBranch;
        private String noEmp;
        private String contactno;
        private Integer paidtimes;
        private Long seqno;
    }
}