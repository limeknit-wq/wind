package com.appdoggaebi.megaliferootback.contract.domain.entity;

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
@Table(name = "CR_NEWCONTRACT_TRANS_HIS")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CrNEWCONTRACTTRANSHis.Id.class)
public class CrNEWCONTRACTTRANSHis {

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @jakarta.persistence.Id
    @Column(name = "MODIFY_YYMM", length = 6)
    private String modifyYymm;

    @jakarta.persistence.Id
    @Column(name = "CONTACTNO", length = 20)
    private String contactno;

    @Column(name = "BF_CD_BRANCH", length = 10)
    private String bfCdBranch;

    @Column(name = "BF_NM_BRANCH", length = 50)
    private String bfNmBranch;

    @Column(name = "BF_CD_TEAM", length = 10)
    private String bfCdTeam;

    @Column(name = "BF_NM_TEAM", length = 50)
    private String bfNmTeam;

    @Column(name = "BF_CD_COMPANY", length = 10)
    private String bfCdCompany;

    @Column(name = "BF_NM_COMPANY", length = 50)
    private String bfNmCompany;

    @Column(name = "AF_CD_BRANCH", length = 10)
    private String afCdBranch;

    @Column(name = "AF_NM_BRANCH", length = 50)
    private String afNmBranch;

    @Column(name = "AF_CD_TEAM", length = 10)
    private String afCdTeam;

    @Column(name = "AF_NM_TEAM", length = 50)
    private String afNmTeam;

    @Column(name = "AF_CD_COMPANY", length = 10)
    private String afCdCompany;

    @Column(name = "AF_NM_COMPANY", length = 50)
    private String afNmCompany;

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
        private String modifyYymm;
        private String contactno;
    }
}