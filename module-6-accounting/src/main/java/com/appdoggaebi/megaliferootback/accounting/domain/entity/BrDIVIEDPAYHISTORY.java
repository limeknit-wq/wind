package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "BR_DIVIEDPAY_HISTORY")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BrDIVIEDPAYHISTORY.Id.class)
public class BrDIVIEDPAYHISTORY {

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "CONTACTNO", length = 20)
    private String contactno;

    @jakarta.persistence.Id
    @Column(name = "PAY_YYMM", length = 6)
    private String payYymm;

    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @Column(name = "PREMIUM_TOTAL")
    private Long premiumTotal;

    @Column(name = "DIVIED_AMOUNT")
    private Long diviedAmount;

    @Column(name = "HOLD_AMOUNT")
    private Long holdAmount;

    @Column(name = "BALANCE_AMOUNT")
    private Long balanceAmount;

    @Column(name = "PAY_AMOUNT")
    private Long payAmount;

    @Column(name = "PAY_TIMES")
    private Integer payTimes;

    @Column(name = "YN_TARGET", length = 1)
    private String ynTarget;

    @Column(name = "YN_FINISH", length = 1)
    private String ynFinish;

    @Column(name = "EXP_YYMM", length = 6)
    private String expYymm;

    @Column(name = "EXP_NO_EMP", length = 10)
    private String expNoEmp;

    @Column(name = "EXP_REGDT", length = 8)
    private String expRegdt;

    @Column(name = "EXP_REASON", length = 10)
    private String expReason;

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
        private String payYymm;
    }
}