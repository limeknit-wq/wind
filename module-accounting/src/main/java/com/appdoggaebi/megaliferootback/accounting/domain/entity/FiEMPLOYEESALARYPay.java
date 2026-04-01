package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FI_EMPLOYEE_SALARY_PAY")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FiEMPLOYEESALARYPay.Id.class)
public class FiEMPLOYEESALARYPay {

    @jakarta.persistence.Id
    @Column(name = "PAY_YYMM", length = 6)
    private String payYymm;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @Column(name = "NM_KORNAME", length = 30)
    private String nmKorname;

    @Column(name = "CD_JOBRES", length = 10)
    private String cdJobres;

    @Column(name = "NO_RES", length = 13)
    private String noRes;

    @Column(name = "BANK_NAME", length = 20)
    private String bankName;

    @Column(name = "DEPOSITOR", length = 30)
    private String depositor;

    @Column(name = "ACCOUNTNUM", length = 20)
    private String accountnum;

    @Column(name = "DEPENDENT_CNT")
    private Integer dependentCnt;

    @Column(name = "PAY_TOTAL")
    private Long payTotal;

    @Column(name = "MON_SALARY")
    private Long monSalary;

    @Column(name = "BASE_SALARY")
    private Long baseSalary;

    @Column(name = "PAY_MEALS")
    private Long payMeals;

    @Column(name = "PAY_CAR")
    private Long payCar;

    @Column(name = "TAX_WORK")
    private Long taxWork;

    @Column(name = "TAX_JUMIN")
    private Long taxJumin;

    @Column(name = "INS_MEDICAL")
    private Long insMedical;

    @Column(name = "INS_TREATMENT")
    private Long insTreatment;

    @Column(name = "INS_PENSION")
    private Long insPension;

    @Column(name = "INS_WORK")
    private Long insWork;

    @Column(name = "ETC_PAY1")
    private Long etcPay1;

    @Column(name = "ETC_PAY2")
    private Long etcPay2;

    @Column(name = "PERSON_4INS")
    private Long person4ins;

    @Column(name = "COMPANY_4INS")
    private Long company4ins;

    @Column(name = "PAY_TAKEHOME")
    private Long payTakehome;

    @Column(name = "DEDUCT_TOTAL")
    private Long deductTotal;

    @Column(name = "PAY_BONUS")
    private Long payBonus;

    @Column(name = "REMARK", length = 100)
    private String remark;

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