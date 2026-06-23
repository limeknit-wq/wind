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
@Table(name = "CP_MONTH_COLLECT_HIS")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CpMONTHCOLLECTHis.Id.class)
public class CpMONTHCOLLECTHis {

    @jakarta.persistence.Id
    @Column(name = "BASE_YYMM", length = 6)
    private String baseYymm;

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @jakarta.persistence.Id
    @Column(name = "CD_TEAM", length = 10)
    private String cdTeam;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @jakarta.persistence.Id
    @Column(name = "CONTACTNO", length = 20)
    private String contactno;

    @jakarta.persistence.Id
    @Column(name = "NAP_TIMES")
    private Integer napTimes;

    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @Column(name = "DT_ENTRY", length = 8)
    private String dtEntry;

    @Column(name = "NAP_METHOD", length = 10)
    private String napMethod;

    @Column(name = "LAST_MON", length = 6)
    private String lastMon;

    @Column(name = "NAP_GUBUN", length = 10)
    private String napGubun;

    @Column(name = "DUTY_NUM")
    private Integer dutyNum;

    @Column(name = "MON_PREMIUM")
    private Long monPremium;

    @Column(name = "DUTY_PREMIUM")
    private Long dutyPremium;

    @Column(name = "DT_PRE_DEPOSIT", length = 8)
    private String dtPreDeposit;

    @Column(name = "DPST_PRE_PREMIUM")
    private Long dpstPrePremium;

    @Column(name = "DT_DEPOSIT", length = 8)
    private String dtDeposit;

    @Column(name = "DPST_PREMIUM")
    private Long dpstPremium;

    @Column(name = "ACCURE_PREMIUM")
    private Long accurePremium;

    @Column(name = "REF_RCVMON", length = 10)
    private String refRcvmon;

    @Column(name = "CLT_STATUS", length = 10)
    private String cltStatus;

    @Column(name = "CLT_METHOD", length = 30)
    private String cltMethod;

    @Column(name = "DT_TRANS", length = 10)
    private String dtTrans;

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
        private String baseYymm;
        private String cdDept;
        private String cdTeam;
        private String noEmp;
        private String contactno;
        private Integer napTimes;
    }
}