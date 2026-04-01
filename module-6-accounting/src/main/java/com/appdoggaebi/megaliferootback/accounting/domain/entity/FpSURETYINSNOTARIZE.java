package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FP_SURETYINS_NOTARIZE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FpSURETYINSNOTARIZE.Id.class)
public class FpSURETYINSNOTARIZE {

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

    @Column(name = "JOINT_NAME", length = 30)
    private String jointName;

    @Column(name = "JOINT_JUMIN", length = 20)
    private String jointJumin;

    @Column(name = "JOINT_HP", length = 15)
    private String jointHp;

    @Column(name = "YN_CERTIFICATE", length = 1)
    private String ynCertificate;

    @Column(name = "YN_ATTORNEY", length = 1)
    private String ynAttorney;

    @Column(name = "DT_CERTIFICATE", length = 8)
    private String dtCertificate;

    @Column(name = "DT_NOTARIZE", length = 8)
    private String dtNotarize;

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