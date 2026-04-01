package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "OG_DEPTCLASS")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(OgDEPTCLASS.Id.class)
public class OgDEPTCLASS {

    @jakarta.persistence.Id
    @Column(name = "DT_REORG", length = 6)
    private String dtReorg;

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @Column(name = "NM_DEPT", length = 50)
    private String nmDept;

    @Column(name = "NM_DEPT_S", length = 20)
    private String nmDeptS;

    @Column(name = "NM_DEPT_ENG", length = 50)
    private String nmDeptEng;

    @Column(name = "NO_LEVEL", length = 10)
    private String noLevel;

    @Column(name = "NO_TREELVL")
    private Integer noTreelvl;

    @Column(name = "CD_DIVISION", length = 10)
    private String cdDivision;

    @Column(name = "CD_REGION", length = 10)
    private String cdRegion;

    @Column(name = "NO_LVLSEQ")
    private Integer noLvlseq;

    @Column(name = "NO_SORT")
    private Integer noSort;

    @Column(name = "NO_SORT2")
    private Integer noSort2;

    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @Column(name = "DT_FROM", length = 8)
    private String dtFrom;

    @Column(name = "DT_TO", length = 8)
    private String dtTo;

    @Column(name = "NM_REMARK", length = 30)
    private String nmRemark;

    @Column(name = "YN_FOREIGN", length = 1)
    private String ynForeign;

    @Column(name = "CD_DEPT_GR", length = 10)
    private String cdDeptGr;

    @Column(name = "CD_COSTCT", length = 10)
    private String cdCostct;

    @Column(name = "CD_SEC", length = 10)
    private String cdSec;

    @Column(name = "CD_ACC", length = 10)
    private String cdAcc;

    @Column(name = "YN_USE", length = 1)
    private String ynUse;

    @Column(name = "YN_VIEW", length = 1)
    private String ynView;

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
        private String dtReorg;
        private String cdDept;
    }
}