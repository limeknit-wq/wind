package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BrDIVISIONDEDUCTACCOUNT;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto1_DivisionDeduct {

    private String accyymm;
    private String cdDivision;
    private String cdCompany;
    private String longshortGb;
    private String isrcorpcd;
    private Long deductAmt01;
    private Long deductAmt02;
    private Long deductAmt03;
    private Long deductAmt04;
    private Long deductAmt05;
    private Long deductAmt06;
    private Long deductTax;
    private Long sendAmount;
    private String noRegist;
    private LocalDateTime dtRegist;
    private String noModify;
    private LocalDateTime dtModify;

    public Dto1_DivisionDeduct(BrDIVISIONDEDUCTACCOUNT entity) {
        this.accyymm = entity.getAccyymm();
        this.cdDivision = entity.getCdDivision();
        this.cdCompany = entity.getCdCompany();
        this.longshortGb = entity.getLongshortGb();
        this.isrcorpcd = entity.getIsrcorpcd();
        this.deductAmt01 = entity.getDeductAmt01();
        this.deductAmt02 = entity.getDeductAmt02();
        this.deductAmt03 = entity.getDeductAmt03();
        this.deductAmt04 = entity.getDeductAmt04();
        this.deductAmt05 = entity.getDeductAmt05();
        this.deductAmt06 = entity.getDeductAmt06();
        this.deductTax = entity.getDeductTax();
        this.sendAmount = entity.getSendAmount();
        this.noRegist = entity.getNoRegist();
        this.dtRegist = entity.getDtRegist();
        this.noModify = entity.getNoModify();
        this.dtModify = entity.getDtModify();
    }
}
