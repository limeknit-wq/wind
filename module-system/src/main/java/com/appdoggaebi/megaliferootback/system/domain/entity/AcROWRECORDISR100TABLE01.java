package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "AC_ROWRECORD_ISR100_TABLE01")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(AcROWRECORDISR100TABLE01.Id.class)
public class AcROWRECORDISR100TABLE01 {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "CONTACTNO", length = 20)
    private String contactno;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "CD_BRANCH_M", length = 10)
    private String cdBranchM;

    @Column(name = "NO_EMP_M", length = 10)
    private String noEmpM;

    @Column(name = "NM_EMP_M", length = 10)
    private String nmEmpM;

    @Column(name = "T01_F01", length = 10)
    private String t01F01;

    @Column(name = "T01_F02", length = 30)
    private String t01F02;

    @Column(name = "T01_F03", length = 8)
    private String t01F03;

    @Column(name = "T01_F04", length = 50)
    private String t01F04;

    @Column(name = "T01_F05", length = 50)
    private String t01F05;

    @Column(name = "T01_F06", length = 100)
    private String t01F06;

    @Column(name = "T01_F07", length = 10)
    private String t01F07;

    @Column(name = "T01_F08")
    private Long t01F08;

    @Column(name = "T01_F09")
    private Long t01F09;

    @Column(name = "T01_F10")
    private Long t01F10;

    @Column(name = "T01_F11")
    private Long t01F11;

    @Column(name = "T01_F12")
    private Long t01F12;

    @Column(name = "T01_F13")
    private Long t01F13;

    @Column(name = "T01_F14")
    private Long t01F14;

    @Column(name = "T01_F15")
    private Long t01F15;

    @Column(name = "T01_F16")
    private Long t01F16;

    @Column(name = "T01_F17")
    private Long t01F17;

    @Column(name = "T01_F18", length = 200)
    private String t01F18;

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
        private String isrcorpcd;
        private String contactno;
        private Long seqno;
    }
}