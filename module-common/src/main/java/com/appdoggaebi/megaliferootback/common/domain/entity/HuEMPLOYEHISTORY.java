package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "HU_EMPLOYE_HISTORY")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(HuEMPLOYEHISTORY.Id.class)
public class HuEMPLOYEHISTORY {

    @jakarta.persistence.Id
    @Column(name = "NO_RES", length = 13)
    private String noRes;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "GB_HISTORY", length = 10)
    private String gbHistory;

    @Column(name = "BF_NO_EMP", length = 10)
    private String bfNoEmp;

    @Column(name = "BF_NM_KORNAME", length = 30)
    private String bfNmKorname;

    @Column(name = "BF_CD_COMPANY", length = 10)
    private String bfCdCompany;

    @Column(name = "BF_CD_BRANCH", length = 10)
    private String bfCdBranch;

    @Column(name = "BF_CD_TEAM", length = 10)
    private String bfCdTeam;

    @Column(name = "BF_CD_JOBRES", length = 10)
    private String bfCdJobres;

    @Column(name = "BF_CD_AUTORITY", length = 10)
    private String bfCdAutority;

    @Column(name = "HISTORY_DATE", length = 8)
    private String historyDate;

    @Column(name = "AF_NO_EMP", length = 10)
    private String afNoEmp;

    @Column(name = "AF_NM_KORNAME", length = 30)
    private String afNmKorname;

    @Column(name = "AF_CD_COMPANY", length = 10)
    private String afCdCompany;

    @Column(name = "AF_CD_BRANCH", length = 10)
    private String afCdBranch;

    @Column(name = "AF_CD_TEAM", length = 10)
    private String afCdTeam;

    @Column(name = "AF_CD_JOBRES", length = 10)
    private String afCdJobres;

    @Column(name = "AF_CD_AUTORITY", length = 10)
    private String afCdAutority;

    @Column(name = "ETC_MEMO", length = 50)
    private String etcMemo;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

    @Column(name = "NEW_CD_BRANCH", length = 10)
    private String newCdBranch;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String noRes;
        private Long seqno;
    }
}