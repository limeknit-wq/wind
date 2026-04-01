package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "BR_GUARANTEE_SHORTS")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BrGUARANTEESHORTS.Id.class)
public class BrGUARANTEESHORTS {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_DIVISION", length = 10)
    private String cdDivision;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "BR_GUBUN", length = 10)
    private String brGubun;

    @Column(name = "PAY_GUBUN", length = 10)
    private String payGubun;

    @Column(name = "SALES_MON")
    private Integer salesMon;

    @Column(name = "BASE_AMT")
    private Long baseAmt;

    @Column(name = "DECIDE_AMT")
    private Long decideAmt;

    @Column(name = "IPBO_AMT")
    private Long ipboAmt;

    @Column(name = "OVERSHORT_AMT")
    private Long overshortAmt;

    @Column(name = "BASE_DIV3")
    private Long baseDiv3;

    @Column(name = "DECIDE_DIV3")
    private Long decideDiv3;

    @Column(name = "OVERSHORT_DIV3")
    private Long overshortDiv3;

    @Column(name = "UNDECIDE_AMT")
    private Long undecideAmt;

    @Column(name = "P1MON_AMT")
    private Long p1monAmt;

    @Column(name = "P2MON_AMT")
    private Long p2monAmt;

    @Column(name = "P3MON_AMT")
    private Long p3monAmt;

    @Column(name = "SURETYINS_AMT")
    private Long suretyinsAmt;

    @Column(name = "JOINTSURETY_AMT")
    private Long jointsuretyAmt;

    @Column(name = "MORTGAGE_AMT")
    private Long mortgageAmt;

    @Column(name = "DEPOSIT_AMT")
    private Long depositAmt;

    @Column(name = "PROMISS_AMT")
    private Long promissAmt;

    @Column(name = "RISK_AMT")
    private Long riskAmt;

    @Column(name = "RISK_RETURN")
    private Long riskReturn;

    @Column(name = "RISK_BALANCE")
    private Long riskBalance;

    @Column(name = "KEEP_AMT")
    private Long keepAmt;

    @Column(name = "PLEDGE_AMT")
    private Long pledgeAmt;

    @Column(name = "DIVISION_QRT")
    private Long divisionQrt;

    @Column(name = "BRANCH_QRT")
    private Long branchQrt;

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
        private String cdDivision;
        private Long seqno;
    }
}