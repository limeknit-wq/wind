package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiEMPLOYEESALARYPay;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto2_FiEmployeeSalaryPay {

    private String payYymm;
    private String noEmp;
    private String cdDept;
    private String nmKorname;
    private String cdJobres;
    private String noRes;
    private String bankName;
    private String depositor;
    private String accountnum;
    private Integer dependentCnt;
    private Long payTotal;
    private Long monSalary;
    private Long baseSalary;
    private Long payMeals;
    private Long payCar;
    private Long taxWork;
    private Long taxJumin;
    private Long insMedical;
    private Long insTreatment;
    private Long insPension;
    private Long insWork;
    private Long etcPay1;
    private Long etcPay2;
    private Long person4ins;
    private Long company4ins;
    private Long payTakehome;
    private Long deductTotal;
    private Long payBonus;
    private String remark;
    private String noRegist;
    private LocalDateTime dtRegist;
    private String noModify;
    private LocalDateTime dtModify;

    public Dto2_FiEmployeeSalaryPay(FiEMPLOYEESALARYPay entity) {
        this.payYymm = entity.getPayYymm();
        this.noEmp = entity.getNoEmp();
        this.cdDept = entity.getCdDept();
        this.nmKorname = entity.getNmKorname();
        this.cdJobres = entity.getCdJobres();
        this.noRes = entity.getNoRes();
        this.bankName = entity.getBankName();
        this.depositor = entity.getDepositor();
        this.accountnum = entity.getAccountnum();
        this.dependentCnt = entity.getDependentCnt();
        this.payTotal = entity.getPayTotal();
        this.monSalary = entity.getMonSalary();
        this.baseSalary = entity.getBaseSalary();
        this.payMeals = entity.getPayMeals();
        this.payCar = entity.getPayCar();
        this.taxWork = entity.getTaxWork();
        this.taxJumin = entity.getTaxJumin();
        this.insMedical = entity.getInsMedical();
        this.insTreatment = entity.getInsTreatment();
        this.insPension = entity.getInsPension();
        this.insWork = entity.getInsWork();
        this.etcPay1 = entity.getEtcPay1();
        this.etcPay2 = entity.getEtcPay2();
        this.person4ins = entity.getPerson4ins();
        this.company4ins = entity.getCompany4ins();
        this.payTakehome = entity.getPayTakehome();
        this.deductTotal = entity.getDeductTotal();
        this.payBonus = entity.getPayBonus();
        this.remark = entity.getRemark();
        this.noRegist = entity.getNoRegist();
        this.dtRegist = entity.getDtRegist();
        this.noModify = entity.getNoModify();
        this.dtModify = entity.getDtModify();
    }
}
