package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "BR_DIVIEDRETURN_TARGET_ROWDATA")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BrDIVIEDRETURNTARGETROWDATA.Id.class)
public class BrDIVIEDRETURNTARGETROWDATA {

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "CONTACTNO", length = 20)
    private String contactno;

    @Column(name = "RTN_YYMM", length = 6)
    private String rtnYymm;

    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "NM_KORNAME", length = 30)
    private String nmKorname;

    @Column(name = "CONTACTDT", length = 8)
    private String contactdt;

    @Column(name = "BOJONG_CODE", length = 10)
    private String bojongCode;

    @Column(name = "PAIDMETHOD", length = 10)
    private String paidmethod;

    @Column(name = "INSURANCEFEE")
    private Long insurancefee;

    @Column(name = "CONVERTFEE")
    private Long convertfee;

    @Column(name = "RETURN_TOTAL")
    private Long returnTotal;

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
        private String isrcorpcd;
        private String contactno;
    }
}