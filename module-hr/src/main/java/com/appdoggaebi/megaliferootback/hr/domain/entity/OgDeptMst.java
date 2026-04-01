package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "OG_DEPT_MST")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class OgDeptMst {

    @Id
    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @Column(name = "NM_DEPT", length = 50)
    private String nmDept;

    @Column(name = "NM_DEPT_S", length = 20)
    private String nmDeptS;

    @Column(name = "NM_DEPT_ENG", length = 50)
    private String nmDeptEng;

    @Column(name = "GBN_DEPT", length = 2)
    private String gbnDept;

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

    @Column(name = "DT_CHANGE", length = 8)
    private String dtChange;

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

    @Column(name = "OLD_CD_DEPT", length = 10)
    private String oldCdDept;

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

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

    @Column(name = "NEW_DEPT", columnDefinition = "nchar(10)")
    private String newDept;

}