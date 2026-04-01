package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_INCOMEITEMCODE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsINCOMEITEMCODE.Id.class)
public class IsINCOMEITEMCODE {

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "INITEMGBCD", length = 10)
    private String initemgbcd;

    @jakarta.persistence.Id
    @Column(name = "INITEMCD", length = 10)
    private String initemcd;

    @Column(name = "INITEMNM", length = 50)
    private String initemnm;

    @Column(name = "SORTNUM")
    private Integer sortnum;

    @Column(name = "USEYN", length = 1)
    private String useyn;

    @Column(name = "BIGO", length = 150)
    private String bigo;

    @Column(name = "CSDBFAF", length = 2)
    private String csdbfaf;

    @Column(name = "YN_FPTARGET", length = 1)
    private String ynFptarget;

    @Column(name = "YN_INCOMESUM", length = 1)
    private String ynIncomesum;

    @Column(name = "FP_RATE", precision = 5, scale = 1)
    private BigDecimal fpRate;

    @Column(name = "YN_RETURNSUM", length = 1)
    private String ynReturnsum;

    @Column(name = "YN_RATE", length = 1)
    private String ynRate;

    @Column(name = "YN_CALC_BTN", length = 1)
    private String ynCalcBtn;

    @Column(name = "CALCNUM")
    private Integer calcnum;

    @Column(name = "CALCYN", length = 1)
    private String calcyn;

    @Column(name = "REDISTYN", length = 1)
    private String redistyn;

    @Column(name = "YN_SUM_CONTACT", length = 1)
    private String ynSumContact;

    @Column(name = "YN_INCOMESUM_COMP", length = 1)
    private String ynIncomesumComp;

    @Column(name = "YN_INCOMESUM_JISA", length = 1)
    private String ynIncomesumJisa;

    @Column(name = "YN_RPT_INCOME", length = 1)
    private String ynRptIncome;

    @Column(name = "RPT_INITEMCD_DTL", length = 10)
    private String rptInitemcdDtl;

    @Column(name = "RPT_INITEMCD_TOT", length = 10)
    private String rptInitemcdTot;

    @Column(name = "RPT_INITEMCD_OUT", length = 10)
    private String rptInitemcdOut;

    @Column(name = "FP_INITEMCD", length = 10)
    private String fpInitemcd;

    @Column(name = "OLD_INITEMGBCD", length = 10)
    private String oldInitemgbcd;

    @Column(name = "OLD_INITEMCD", length = 10)
    private String oldInitemcd;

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
        private String initemgbcd;
        private String initemcd;
    }
}