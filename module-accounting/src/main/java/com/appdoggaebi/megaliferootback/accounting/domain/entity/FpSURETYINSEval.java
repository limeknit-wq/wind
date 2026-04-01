package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FP_SURETYINS_EVAL")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FpSURETYINSEval.Id.class)
public class FpSURETYINSEval {

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @jakarta.persistence.Id
    @Column(name = "DT_ENTRY", length = 8)
    private String dtEntry;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "NM_KORNAME", length = 30)
    private String nmKorname;

    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @Column(name = "NM_BRANCH", length = 30)
    private String nmBranch;

    @Column(name = "JUMIN_NUM", length = 20)
    private String juminNum;

    @Column(name = "TEL_NUM", length = 15)
    private String telNum;

    @Column(name = "APPLICAT_AMT")
    private Long applicatAmt;

    @Column(name = "YN_AGREE", length = 1)
    private String ynAgree;

    @Column(name = "YN_POSSIBLE", length = 1)
    private String ynPossible;

    @Column(name = "DENY_REASON", length = 50)
    private String denyReason;

    @Column(name = "ABLE_CONDITION", length = 50)
    private String ableCondition;

    @Column(name = "POSSIBLE_AMT")
    private Long possibleAmt;

    @Column(name = "ADMISSION_FEE")
    private Long admissionFee;

    @Column(name = "EVAL_STATUS", length = 1)
    private String evalStatus;

    @Column(name = "BIGO", length = 50)
    private String bigo;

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
        private String dtEntry;
        private String noEmp;
    }
}