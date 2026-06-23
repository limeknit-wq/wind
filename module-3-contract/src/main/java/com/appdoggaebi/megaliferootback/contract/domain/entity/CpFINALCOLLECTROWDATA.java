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
@Table(name = "CP_FINALCOLLECT_ROWDATA")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CpFINALCOLLECTROWDATA.Id.class)
public class CpFINALCOLLECTROWDATA {

    @jakarta.persistence.Id
    @Column(name = "RCVYYMM", length = 6)
    private String rcvyymm;

    @jakarta.persistence.Id
    @Column(name = "CONTACTNO", length = 20)
    private String contactno;

    @Column(name = "PAIDTIMES")
    private Integer paidtimes;

    @Column(name = "PAIDCNT")
    private Integer paidcnt;

    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @Column(name = "ORIGINEMPNO", length = 10)
    private String originempno;

    @Column(name = "ORIGINEMPNM", length = 30)
    private String originempnm;

    @Column(name = "CONTACTDT", length = 8)
    private String contactdt;

    @Column(name = "CONTACTORNM", length = 30)
    private String contactornm;

    @Column(name = "INSURANCEFEE")
    private Long insurancefee;

    @Column(name = "DEPOSIT_DT", length = 8)
    private String depositDt;

    @Column(name = "DEPOSIT_AMT")
    private Long depositAmt;

    @Column(name = "LAST_MON", length = 6)
    private String lastMon;

    @Column(name = "COLLECT_MTD", length = 20)
    private String collectMtd;

    @Column(name = "RECEIVE_STS", length = 20)
    private String receiveSts;

    @Column(name = "CONTRACT_STS", length = 20)
    private String contractSts;

    @Column(name = "INSURANCE_STS", length = 20)
    private String insuranceSts;

    @Column(name = "DELAYMON_CNT")
    private Integer delaymonCnt;

    @Column(name = "CON_COMPANY", length = 10)
    private String conCompany;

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
        private String rcvyymm;
        private String contactno;
    }
}