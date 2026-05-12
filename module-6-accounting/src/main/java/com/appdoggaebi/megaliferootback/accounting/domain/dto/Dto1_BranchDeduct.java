package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BrBRANCHDEDUCT;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto1_BranchDeduct {

    private String accyymm;
    private String cdDept;
    private String excelDeptnm;
    private Long deductF01;
    private Long deductF02;
    private Long deductF03;
    private Long deductF04;
    private Long deductF05;
    private Long deductF06;
    private Long deductF07;
    private Long deductF08;
    private Long deductF09;
    private Long deductF10;
    private Long deductF11;
    private Long deductF16;
    private Long deductF17;
    private Long deductF18;
    private Long deductF19;
    private Long deductF20;
    private Long deductF12;
    private Long deductF13;
    private Long deductF14;
    private Long deductF21;
    private Long deductF22;
    private Long deductF23;
    private Long deductF24;
    private Long deductF25;
    private Long deductF15;
    private String bigoRemark;
    private String noRegist;
    private LocalDateTime dtRegist;
    private String noModify;
    private LocalDateTime dtModify;

    public Dto1_BranchDeduct(BrBRANCHDEDUCT entity) {
        this.accyymm = entity.getAccyymm();
        this.cdDept = entity.getCdDept();
        this.excelDeptnm = entity.getExcelDeptnm();
        this.deductF01 = entity.getDeductF01();
        this.deductF02 = entity.getDeductF02();
        this.deductF03 = entity.getDeductF03();
        this.deductF04 = entity.getDeductF04();
        this.deductF05 = entity.getDeductF05();
        this.deductF06 = entity.getDeductF06();
        this.deductF07 = entity.getDeductF07();
        this.deductF08 = entity.getDeductF08();
        this.deductF09 = entity.getDeductF09();
        this.deductF10 = entity.getDeductF10();
        this.deductF11 = entity.getDeductF11();
        this.deductF16 = entity.getDeductF16();
        this.deductF17 = entity.getDeductF17();
        this.deductF18 = entity.getDeductF18();
        this.deductF19 = entity.getDeductF19();
        this.deductF20 = entity.getDeductF20();
        this.deductF12 = entity.getDeductF12();
        this.deductF13 = entity.getDeductF13();
        this.deductF14 = entity.getDeductF14();
        this.deductF21 = entity.getDeductF21();
        this.deductF22 = entity.getDeductF22();
        this.deductF23 = entity.getDeductF23();
        this.deductF24 = entity.getDeductF24();
        this.deductF25 = entity.getDeductF25();
        this.deductF15 = entity.getDeductF15();
        this.bigoRemark = entity.getBigoRemark();
        this.noRegist = entity.getNoRegist();
        this.dtRegist = entity.getDtRegist();
        this.noModify = entity.getNoModify();
        this.dtModify = entity.getDtModify();
    }
}
