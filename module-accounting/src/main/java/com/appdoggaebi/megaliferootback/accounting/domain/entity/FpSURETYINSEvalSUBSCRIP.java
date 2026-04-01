package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FP_SURETYINS_EVAL_SUBSCRIP")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FpSURETYINSEvalSUBSCRIP.Id.class)
public class FpSURETYINSEvalSUBSCRIP {

    @jakarta.persistence.Id
    @Column(name = "DT_ENTRY", length = 8)
    private String dtEntry;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "NM_KORNAME", length = 30)
    private String nmKorname;

    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @Column(name = "JUMIN_NUM", length = 20)
    private String juminNum;

    @Column(name = "TEL_NUM", length = 15)
    private String telNum;

    @Column(name = "ENTRY_METHOD", length = 10)
    private String entryMethod;

    @Column(name = "YN_AGREE", length = 1)
    private String ynAgree;

    @Column(name = "YN_DELEGATE", length = 1)
    private String ynDelegate;

    @Column(name = "APPLICAT_AMT")
    private Long applicatAmt;

    @Column(name = "NO_POBOX", length = 20)
    private String noPobox;

    @Column(name = "NO_CERTIFICATE", length = 20)
    private String noCertificate;

    @Column(name = "NO_NOTARIZE", length = 20)
    private String noNotarize;

    @Column(name = "INSUR_START", length = 8)
    private String insurStart;

    @Column(name = "INSUR_END", length = 8)
    private String insurEnd;

    @Column(name = "CONTRACT_START", length = 8)
    private String contractStart;

    @Column(name = "CONTRACT_END", length = 8)
    private String contractEnd;

    @Column(name = "YN_DEPOSIT", length = 1)
    private String ynDeposit;

    @Column(name = "DT_DEPOSIT", length = 8)
    private String dtDeposit;

    @Column(name = "NM_DEPOSIT", length = 50)
    private String nmDeposit;

    @Column(name = "INSURANCE_FEE")
    private Long insuranceFee;

    @Column(name = "DEDUCT_AMT")
    private Long deductAmt;

    @Column(name = "DEDUCT_YM", length = 6)
    private String deductYm;

    @Column(name = "INCREASE_DT", length = 8)
    private String increaseDt;

    @Column(name = "INCREASE_AMT")
    private Long increaseAmt;

    @Column(name = "YN_POSSIBLE", length = 1)
    private String ynPossible;

    @Column(name = "KCB_GRADE", length = 10)
    private String kcbGrade;

    @Column(name = "DENY_REASON", length = 50)
    private String denyReason;

    @Column(name = "OTHER_CONRACT", length = 50)
    private String otherConract;

    @Column(name = "ABLE_AMOUNT")
    private Long ableAmount;

    @Column(name = "ABLE_CONDITION", length = 50)
    private String ableCondition;

    @Column(name = "ADMISSION_FEE")
    private Long admissionFee;

    @Column(name = "EVAL_STATUS", length = 10)
    private String evalStatus;

    @Column(name = "INSU_STATUS", length = 10)
    private String insuStatus;

    @Column(name = "BIGO1", length = 50)
    private String bigo1;

    @Column(name = "BIGO2", length = 50)
    private String bigo2;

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
        private String dtEntry;
        private String noEmp;
        private Long seqno;
    }
}