package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "HU_PERSON_MST2")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(HuPERSONMst2.Id.class)
public class HuPERSONMst2 {

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @jakarta.persistence.Id
    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @jakarta.persistence.Id
    @Column(name = "NM_KORNAME", length = 40)
    private String nmKorname;

    @jakarta.persistence.Id
    @Column(name = "YN_RETIRE", length = 1)
    private String ynRetire;

    @jakarta.persistence.Id
    @Column(name = "ACCTARGETYN", length = 1)
    private String acctargetyn;

    @jakarta.persistence.Id
    @Column(name = "DIVTARGETYN", length = 1)
    private String divtargetyn;

    @jakarta.persistence.Id
    @Column(name = "STANDARDYN", length = 1)
    private String standardyn;

    @jakarta.persistence.Id
    @Column(name = "YN_MOVETARKET", length = 10)
    private String ynMovetarket;

    @jakarta.persistence.Id
    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @jakarta.persistence.Id
    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @jakarta.persistence.Id
    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @jakarta.persistence.Id
    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @Column(name = "ENCRYPT_RES", columnDefinition = "varbinary(128)")
    private byte[] encryptRes;

    @Column(name = "NM_CHINAME", length = 40)
    private String nmChiname;

    @Column(name = "NM_ENGNAME", length = 60)
    private String nmEngname;

    @Column(name = "CD_SEX", length = 10)
    private String cdSex;

    @Column(name = "IM_PHOTO", length = 100)
    private String imPhoto;

    @Column(name = "CD_PRECOMPANY", length = 10)
    private String cdPrecompany;

    @Column(name = "DT_COENT", length = 8)
    private String dtCoent;

    @Column(name = "CD_EMPLOYEE", length = 10)
    private String cdEmployee;

    @Column(name = "NM_EMAIL", length = 60)
    private String nmEmail;

    @Column(name = "NM_RESADDR1", length = 60)
    private String nmResaddr1;

    @Column(name = "NM_RESADDR2", length = 60)
    private String nmResaddr2;

    @Column(name = "NO_RESZIP", length = 6)
    private String noReszip;

    @Column(name = "NM_CURRADDR1", length = 60)
    private String nmCurraddr1;

    @Column(name = "NM_CURRADDR2", length = 60)
    private String nmCurraddr2;

    @Column(name = "NO_CURRZIP", length = 6)
    private String noCurrzip;

    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @Column(name = "CD_TEAM", length = 10)
    private String cdTeam;

    @Column(name = "BR_TEAMCODE", length = 10)
    private String brTeamcode;

    @Column(name = "CD_JOBPOS", length = 10)
    private String cdJobpos;

    @Column(name = "CD_JOBRES", length = 10)
    private String cdJobres;

    @Column(name = "CD_JOBROLE", length = 10)
    private String cdJobrole;

    @Column(name = "CD_JOBGROUP", length = 10)
    private String cdJobgroup;

    @Column(name = "ACCOUNTNUM", length = 20)
    private String accountnum;

    @Column(name = "BANKNM", length = 30)
    private String banknm;

    @Column(name = "DEPOSITOR", length = 30)
    private String depositor;

    @Column(name = "DT_RETIRE", length = 8)
    private String dtRetire;

    @Column(name = "DT_SCONTRACT", length = 8)
    private String dtScontract;

    @Column(name = "DT_ECONTRACT", length = 8)
    private String dtEcontract;

    @Column(name = "YN_FOREIGN", length = 1)
    private String ynForeign;

    @Column(name = "CD_NATION", length = 30)
    private String cdNation;

    @Column(name = "FP_YN", length = 1)
    private String fpYn;

    @Column(name = "WORKAREA", length = 10)
    private String workarea;

    @Column(name = "BA_DEPTCD", length = 10)
    private String baDeptcd;

    @Column(name = "FA_DEPTCD", length = 10)
    private String faDeptcd;

    @Column(name = "YN_EDU", length = 1)
    private String ynEdu;

    @Column(name = "LIFE_SUSPEND_YN", length = 1)
    private String lifeSuspendYn;

    @Column(name = "FIRE_SUSPEND_YN", length = 1)
    private String fireSuspendYn;

    @Column(name = "CD_DEPT00", length = 10)
    private String cdDept00;

    @Column(name = "CD_DEPT01", length = 10)
    private String cdDept01;

    @Column(name = "CD_DEPT02", length = 10)
    private String cdDept02;

    @Column(name = "CD_DEPT03", length = 10)
    private String cdDept03;

    @Column(name = "CD_DEPT04", length = 10)
    private String cdDept04;

    @Column(name = "CD_DEPT05", length = 10)
    private String cdDept05;

    @Column(name = "CD_DEPT06", length = 10)
    private String cdDept06;

    @Column(name = "CD_DEPT07", length = 10)
    private String cdDept07;

    @Column(name = "CD_DEPT08", length = 10)
    private String cdDept08;

    @Column(name = "CD_DEPT09", length = 10)
    private String cdDept09;

    @Column(name = "CD_DEPT10", length = 10)
    private String cdDept10;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String noEmp;
        private String cdCompany;
        private String nmKorname;
        private String ynRetire;
        private String acctargetyn;
        private String divtargetyn;
        private String standardyn;
        private String ynMovetarket;
        private String noRegist;
        private LocalDateTime dtRegist;
        private String noModify;
        private LocalDateTime dtModify;
    }
}