package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_COLLECTLIST_ISR206")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsCOLLECTLISTISR206.Id.class)
public class IsCOLLECTLISTISR206 {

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
    @Column(name = "PAIDCNT", length = 10)
    private String paidcnt;

    @jakarta.persistence.Id
    @Column(name = "LASTMON", length = 6)
    private String lastmon;

    @jakarta.persistence.Id
    @Column(name = "CSTATUS", length = 10)
    private String cstatus;

    @jakarta.persistence.Id
    @Column(name = "KEEPSTATUS", length = 20)
    private String keepstatus;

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

    @Column(name = "RCVAPPLY_DATE", length = 8)
    private String rcvapplyDate;

    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @Column(name = "ORIGINEMPNO", length = 10)
    private String originempno;

    @Column(name = "ORIGINEMPNM", length = 30)
    private String originempnm;

    @Column(name = "JOIN_CD_DEPT", length = 10)
    private String joinCdDept;

    @Column(name = "JOINCODE", length = 20)
    private String joincode;

    @Column(name = "JOIN_EMP_NO", length = 10)
    private String joinEmpNo;

    @Column(name = "JOINNAME", length = 30)
    private String joinname;

    @Column(name = "RCV_CD_DEPT", length = 10)
    private String rcvCdDept;

    @Column(name = "RCV_JOIN_CODE", length = 20)
    private String rcvJoinCode;

    @Column(name = "RCV_EMP_NO", length = 10)
    private String rcvEmpNo;

    @Column(name = "RCV_NM_KORNAME", length = 30)
    private String rcvNmKorname;

    @Column(name = "CONTACTORNM", length = 30)
    private String contactornm;

    @Column(name = "INSURANCEFEE")
    private Long insurancefee;

    @Column(name = "DEPOSITFEE")
    private Long depositfee;

    @Column(name = "LASTMON_LAST", length = 6)
    private String lastmonLast;

    @Column(name = "CSTATUS_LAST", length = 10)
    private String cstatusLast;

    @Column(name = "CONTACTSTATUS", length = 20)
    private String contactstatus;

    @Column(name = "LASTDATE", length = 8)
    private String lastdate;

    @Column(name = "CMETHOD", length = 10)
    private String cmethod;

    @Column(name = "CONTACTDT", length = 8)
    private String contactdt;

    @Column(name = "TRANSFERDAY", length = 10)
    private String transferday;

    @Column(name = "C_TELNUM", length = 20)
    private String cTelnum;

    @Column(name = "BIGO", length = 500)
    private String bigo;

    @Column(name = "CON_COMPANY", length = 20)
    private String conCompany;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String accyymm;
        private String isrcorpcd;
        private String contactno;
        private String paidcnt;
        private String lastmon;
        private String cstatus;
        private String keepstatus;
        private String noRegist;
        private LocalDateTime dtRegist;
        private String noModify;
        private LocalDateTime dtModify;
    }
}