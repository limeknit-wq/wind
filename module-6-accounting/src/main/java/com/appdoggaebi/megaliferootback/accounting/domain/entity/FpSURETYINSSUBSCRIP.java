package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FP_SURETYINS_SUBSCRIP")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FpSURETYINSSUBSCRIP.Id.class)
public class FpSURETYINSSUBSCRIP {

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

    @Column(name = "HP_NUM", length = 15)
    private String hpNum;

    @Column(name = "ADMISSION_FEE")
    private Long admissionFee;

    @Column(name = "INSUR_START", length = 8)
    private String insurStart;

    @Column(name = "INSUR_END", length = 8)
    private String insurEnd;

    @Column(name = "INSURANCE_FEE")
    private Long insuranceFee;

    @Column(name = "CONTRACT_START", length = 8)
    private String contractStart;

    @Column(name = "CONTRACT_END", length = 8)
    private String contractEnd;

    @Column(name = "JU_CONTRACTOR", length = 50)
    private String juContractor;

    @Column(name = "APPROV_STATUS", length = 1)
    private String approvStatus;

    @Column(name = "DEPOSITOR", length = 50)
    private String depositor;

    @Column(name = "DT_DEPOSIT", length = 8)
    private String dtDeposit;

    @Column(name = "DEPOSIT_STATUS", length = 1)
    private String depositStatus;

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