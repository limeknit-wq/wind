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
@Table(name = "CP_DAILY_COLLECT_HIS")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CpDAILYCOLLECTHis.Id.class)
public class CpDAILYCOLLECTHis {

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @jakarta.persistence.Id
    @Column(name = "BASE_YYMM", length = 6)
    private String baseYymm;

    @jakarta.persistence.Id
    @Column(name = "DT_ENTRY", length = 8)
    private String dtEntry;

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @jakarta.persistence.Id
    @Column(name = "CONTACTNO", length = 20)
    private String contactno;

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @Column(name = "NM_DEPT", length = 50)
    private String nmDept;

    @Column(name = "NM_KORNAME", length = 30)
    private String nmKorname;

    @Column(name = "NAP_TIMES")
    private Integer napTimes;

    @Column(name = "NAP_METHOD", length = 10)
    private String napMethod;

    @Column(name = "LAST_MON", length = 6)
    private String lastMon;

    @Column(name = "DUTY_NUM")
    private Integer dutyNum;

    @Column(name = "MON_PREMIUM")
    private Long monPremium;

    @Column(name = "DUTY_PREMIUM")
    private Long dutyPremium;

    @Column(name = "DT_DEPOSIT", length = 8)
    private String dtDeposit;

    @Column(name = "DPST_PREMIUM")
    private Long dpstPremium;

    @Column(name = "CONTRACT_STATUS", length = 20)
    private String contractStatus;

    @Column(name = "COLLECT_STATUS", length = 10)
    private String collectStatus;

    @Column(name = "COLLECT_METHOD", length = 30)
    private String collectMethod;

    @Column(name = "DT_TRANSE", length = 10)
    private String dtTranse;

    @Column(name = "DT_CONTRACT", length = 8)
    private String dtContract;

    @Column(name = "CONTRACTOR_NAME", length = 50)
    private String contractorName;

    @Column(name = "CONTRACTOR_TEL", length = 20)
    private String contractorTel;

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
        private String baseYymm;
        private String dtEntry;
        private String cdDept;
        private String noEmp;
        private String contactno;
        private String isrcorpcd;
    }
}