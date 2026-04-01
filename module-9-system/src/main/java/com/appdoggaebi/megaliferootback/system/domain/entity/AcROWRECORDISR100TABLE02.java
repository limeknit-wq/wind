package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "AC_ROWRECORD_ISR100_TABLE02")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(AcROWRECORDISR100TABLE02.Id.class)
public class AcROWRECORDISR100TABLE02 {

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

    @Column(name = "T02_F01", length = 10)
    private String t02F01;

    @Column(name = "T02_F02", length = 30)
    private String t02F02;

    @Column(name = "T02_F03", length = 8)
    private String t02F03;

    @Column(name = "T02_F04", length = 50)
    private String t02F04;

    @Column(name = "T02_F05", length = 100)
    private String t02F05;

    @Column(name = "T02_F06", length = 10)
    private String t02F06;

    @Column(name = "T02_F07", length = 6)
    private String t02F07;

    @Column(name = "T02_F08")
    private Integer t02F08;

    @Column(name = "T02_F09")
    private Long t02F09;

    @Column(name = "T02_F10")
    private Long t02F10;

    @Column(name = "T02_F11")
    private Long t02F11;

    @Column(name = "T02_F12", length = 100)
    private String t02F12;

    @Column(name = "T02_F13")
    private Long t02F13;

    @Column(name = "T02_F14")
    private Long t02F14;

    @Column(name = "T02_F15")
    private Long t02F15;

    @Column(name = "T02_F16", length = 200)
    private String t02F16;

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