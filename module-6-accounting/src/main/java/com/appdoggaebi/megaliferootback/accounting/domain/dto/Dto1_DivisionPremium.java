package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BrDIVISIONPREMIUMACCOUNT;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto1_DivisionPremium {

    private String accyymm;
    private String cdRegion;
    private String cdDivision;
    private String cdBranch;
    private String cdCompany;
    private String longshortGb;
    private String isrcorpcd;
    private Integer newrecCnt;
    private Long newrecMnp;
    private Long convertp;
    private Long accpCar;
    private Long life213Gnr;
    private Long gnrrecCnt;
    private Long gnrrecInsurance;
    private Long sAmount;
    private Long mAmount;
    private Long uAmount;
    private Long aAmount;
    private Long cAmount;
    private Long eAmount;
    private Long gnrAmount;
    private Long returnAmt;
    private Long leasereturnAmt;
    private Long dvPromotion1;
    private Long dvPromotion2;
    private Long brPromotion1;
    private Long fpPromotion1;
    private Long premiumTotal;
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

    public Dto1_DivisionPremium(BrDIVISIONPREMIUMACCOUNT entity) {
        this.accyymm = entity.getAccyymm();
        this.cdRegion = entity.getCdRegion();
        this.cdDivision = entity.getCdDivision();
        this.cdBranch = entity.getCdBranch();
        this.cdCompany = entity.getCdCompany();
        this.longshortGb = entity.getLongshortGb();
        this.isrcorpcd = entity.getIsrcorpcd();
        this.newrecCnt = entity.getNewrecCnt();
        this.newrecMnp = entity.getNewrecMnp();
        this.convertp = entity.getConvertp();
        this.accpCar = entity.getAccpCar();
        this.life213Gnr = entity.getLife213Gnr();
        this.gnrrecCnt = entity.getGnrrecCnt();
        this.gnrrecInsurance = entity.getGnrrecInsurance();
        this.sAmount = entity.getSAmount();
        this.mAmount = entity.getMAmount();
        this.uAmount = entity.getUAmount();
        this.aAmount = entity.getAAmount();
        this.cAmount = entity.getCAmount();
        this.eAmount = entity.getEAmount();
        this.gnrAmount = entity.getGnrAmount();
        this.returnAmt = entity.getReturnAmt();
        this.leasereturnAmt = entity.getLeasereturnAmt();
        this.dvPromotion1 = entity.getDvPromotion1();
        this.dvPromotion2 = entity.getDvPromotion2();
        this.brPromotion1 = entity.getBrPromotion1();
        this.fpPromotion1 = entity.getFpPromotion1();
        this.premiumTotal = entity.getPremiumTotal();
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
