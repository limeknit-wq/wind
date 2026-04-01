package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FI_EMPLOYEE_SALARY_PAY_VER2")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FiEMPLOYEESALARYPayVer2.Id.class)
public class FiEMPLOYEESALARYPayVer2 {

    @jakarta.persistence.Id
    @Column(name = "PAY_YYMM", length = 6)
    private String payYymm;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @Column(name = "NM_KORNAME", length = 30)
    private String nmKorname;

    @Column(name = "CD_JOBRES", length = 10)
    private String cdJobres;

    @Column(name = "DT_COENT", length = 8)
    private String dtCoent;

    @Column(name = "DT_RETIRE", length = 8)
    private String dtRetire;

    @Column(name = "NO_RES", length = 13)
    private String noRes;

    @Column(name = "BANK_NAME", length = 20)
    private String bankName;

    @Column(name = "ACCOUNTNUM", length = 20)
    private String accountnum;

    @Column(name = "DEPOSITOR", length = 30)
    private String depositor;

    @Column(name = "BASE_SALARY")
    private Long baseSalary;

    @Column(name = "NOTAX_FOOD")
    private Long notaxFood;

    @Column(name = "NOTAX_CAR")
    private Long notaxCar;

    @Column(name = "BONUS_AMT")
    private Long bonusAmt;

    @Column(name = "PREPAY_AMT")
    private Long prepayAmt;

    @Column(name = "ETC_AMT")
    private Long etcAmt;

    @Column(name = "PS_FOURINS1")
    private Long psFourins1;

    @Column(name = "PS_FOURINS2")
    private Long psFourins2;

    @Column(name = "PS_FOURINS3")
    private Long psFourins3;

    @Column(name = "PS_FOURINS4")
    private Long psFourins4;

    @Column(name = "TAX_INCOME")
    private Long taxIncome;

    @Column(name = "TAX_AREA")
    private Long taxArea;

    @Column(name = "TAX_RURAL")
    private Long taxRural;

    @Column(name = "RTNTAX_INCOME")
    private Long rtntaxIncome;

    @Column(name = "RTNTAX_AREA")
    private Long rtntaxArea;

    @Column(name = "ETC_DEDUCT")
    private Long etcDeduct;

    @Column(name = "CP_FOURINS1")
    private Long cpFourins1;

    @Column(name = "CP_FOURINS2")
    private Long cpFourins2;

    @Column(name = "CP_FOURINS3")
    private Long cpFourins3;

    @Column(name = "CP_FOURINS4")
    private Long cpFourins4;

    @Column(name = "CP_FOURINS5")
    private Long cpFourins5;

    @Column(name = "RETIRE_FUND")
    private Long retireFund;

    @Column(name = "ADD_DEDUCT")
    private Long addDeduct;

    @Column(name = "PAY_TOTAL")
    private Long payTotal;

    @Column(name = "PERS_TOTAL")
    private Long persTotal;

    @Column(name = "CORP_TOTAL")
    private Long corpTotal;

    @Column(name = "DEDUCT_TOTAL")
    private Long deductTotal;

    @Column(name = "SALARY_AMOUNT")
    private Long salaryAmount;

    @Column(name = "ETC_REMARK", length = 100)
    private String etcRemark;

    @Column(name = "YN_CONFIRM", length = 10)
    private String ynConfirm;

    @Column(name = "YN_SEND", length = 1)
    private String ynSend;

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
        private String payYymm;
        private String noEmp;
    }
}