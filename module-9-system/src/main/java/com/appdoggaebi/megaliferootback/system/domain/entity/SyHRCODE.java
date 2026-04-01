package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_HRCODE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyHRCODE.Id.class)
public class SyHRCODE {

    @jakarta.persistence.Id
    @Column(name = "CL_CODE", length = 10)
    private String clCode;

    @jakarta.persistence.Id
    @Column(name = "CD_CODE", length = 10)
    private String cdCode;

    @Column(name = "NM_CODE", length = 40)
    private String nmCode;

    @Column(name = "NM_REMARK", length = 200)
    private String nmRemark;

    @Column(name = "YN_USE", length = 1)
    private String ynUse;

    @Column(name = "STR_RELATION1", length = 60)
    private String strRelation1;

    @Column(name = "STR_RELATION2", length = 60)
    private String strRelation2;

    @Column(name = "STR_RELATION3", length = 60)
    private String strRelation3;

    @Column(name = "STR_RELATION4", length = 60)
    private String strRelation4;

    @Column(name = "STR_RELATION5", length = 60)
    private String strRelation5;

    @Column(name = "STR_RELATION6", length = 60)
    private String strRelation6;

    @Column(name = "STR_RELATION7", length = 60)
    private String strRelation7;

    @Column(name = "STR_RELATION8", length = 60)
    private String strRelation8;

    @Column(name = "STR_RELATION9", length = 60)
    private String strRelation9;

    @Column(name = "STR_RELATION10", length = 60)
    private String strRelation10;

    @Column(name = "NUM_RELATION1", precision = 18, scale = 4)
    private BigDecimal numRelation1;

    @Column(name = "NUM_RELATION2", precision = 18, scale = 4)
    private BigDecimal numRelation2;

    @Column(name = "NUM_RELATION3")
    private Long numRelation3;

    @Column(name = "NUM_RELATION4")
    private Long numRelation4;

    @Column(name = "YN_SYSTEM", length = 1)
    private String ynSystem;

    @Column(name = "NO_SORT")
    private Integer noSort;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIST", length = 10)
    private String noModist;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String clCode;
        private String cdCode;
    }
}