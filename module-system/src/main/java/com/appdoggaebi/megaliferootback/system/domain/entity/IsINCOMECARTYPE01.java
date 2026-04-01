package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_INCOMECAR_TYPE01")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsINCOMECARTYPE01.Id.class)
public class IsINCOMECARTYPE01 {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "CD_BRANCH_M", length = 10)
    private String cdBranchM;

    @Column(name = "CD_BRANCH_O", length = 10)
    private String cdBranchO;

    @Column(name = "CD_TEAM_M", length = 10)
    private String cdTeamM;

    @Column(name = "CD_TEAM_O", length = 10)
    private String cdTeamO;

    @Column(name = "NO_EMP_M", length = 10)
    private String noEmpM;

    @Column(name = "NM_EMP_M", length = 30)
    private String nmEmpM;

    @Column(name = "NO_EMP_O", length = 10)
    private String noEmpO;

    @Column(name = "NM_EMP_O", length = 30)
    private String nmEmpO;

    @Column(name = "JOINCODE_M", length = 20)
    private String joincodeM;

    @Column(name = "JOINCODE_O", length = 20)
    private String joincodeO;

    @Column(name = "T01_F01", length = 10)
    private String t01F01;

    @Column(name = "T01_F02", length = 20)
    private String t01F02;

    @Column(name = "T01_F03", length = 20)
    private String t01F03;

    @Column(name = "T01_F04", length = 20)
    private String t01F04;

    @Column(name = "T01_F05", length = 10)
    private String t01F05;

    @Column(name = "T01_F06", length = 20)
    private String t01F06;

    @Column(name = "T01_F07", length = 50)
    private String t01F07;

    @Column(name = "T01_F08", length = 20)
    private String t01F08;

    @Column(name = "T01_F09", length = 8)
    private String t01F09;

    @Column(name = "T01_F10")
    private Long t01F10;

    @Column(name = "T01_F11", length = 8)
    private String t01F11;

    @Column(name = "T01_F12", length = 8)
    private String t01F12;

    @Column(name = "T01_F13", length = 10)
    private String t01F13;

    @Column(name = "T01_F14", length = 10)
    private String t01F14;

    @Column(name = "T01_F15", length = 10)
    private String t01F15;

    @Column(name = "T01_F16", length = 10)
    private String t01F16;

    @Column(name = "T01_F17", length = 10)
    private String t01F17;

    @Column(name = "T01_F18", length = 10)
    private String t01F18;

    @Column(name = "T01_F19", precision = 10, scale = 4)
    private BigDecimal t01F19;

    @Column(name = "T01_F20")
    private Long t01F20;

    @Column(name = "T01_F21", length = 15)
    private String t01F21;

    @Column(name = "T01_F22", length = 10)
    private String t01F22;

    @Column(name = "T01_F23", precision = 10, scale = 4)
    private BigDecimal t01F23;

    @Column(name = "T01_F24")
    private Long t01F24;

    @Column(name = "T01_F25", precision = 10, scale = 4)
    private BigDecimal t01F25;

    @Column(name = "T01_F26")
    private Long t01F26;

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
        private String accyymm;
        private String cdCompany;
        private Long seqno;
    }
}