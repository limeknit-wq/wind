package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FI_RETURN_TAX")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FiRETURNTax.Id.class)
public class FiRETURNTax {

    @jakarta.persistence.Id
    @Column(name = "ACCYYYY", length = 4)
    private String accyyyy;

    @jakarta.persistence.Id
    @Column(name = "NO_RES", length = 13)
    private String noRes;

    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "CD_REGION", length = 10)
    private String cdRegion;

    @Column(name = "CD_DIVISION", length = 10)
    private String cdDivision;

    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @Column(name = "NM_KORNAME", length = 30)
    private String nmKorname;

    @Column(name = "CD_JOBRES", length = 10)
    private String cdJobres;

    @Column(name = "YN_RETIRE", length = 1)
    private String ynRetire;

    @Column(name = "RTNTAX_SO")
    private Long rtntaxSo;

    @Column(name = "RTNTAX_JI")
    private Long rtntaxJi;

    @Column(name = "RTNTAX_SP")
    private Long rtntaxSp;

    @Column(name = "DEDUCT_AMT")
    private Long deductAmt;

    @Column(name = "CHARGE_AMT")
    private Long chargeAmt;

    @Column(name = "SEND_AMOUNT")
    private Long sendAmount;

    @Column(name = "ACCOUNTNUM", length = 20)
    private String accountnum;

    @Column(name = "BANKCODE", length = 10)
    private String bankcode;

    @Column(name = "DEPOSITOR", length = 30)
    private String depositor;

    @Column(name = "DEDUCT_REASON", length = 50)
    private String deductReason;

    @Column(name = "ST_SEND", length = 10)
    private String stSend;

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
        private String accyyyy;
        private String noRes;
    }
}