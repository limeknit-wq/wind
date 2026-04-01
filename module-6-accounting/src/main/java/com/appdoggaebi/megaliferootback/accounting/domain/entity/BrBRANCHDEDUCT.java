package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "BR_BRANCH_DEDUCT")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BrBRANCHDEDUCT.Id.class)
public class BrBRANCHDEDUCT {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @Column(name = "EXCEL_DEPTNM", length = 50)
    private String excelDeptnm;

    @Column(name = "DEDUCT_F01")
    private Long deductF01;

    @Column(name = "DEDUCT_F02")
    private Long deductF02;

    @Column(name = "DEDUCT_F03")
    private Long deductF03;

    @Column(name = "DEDUCT_F04")
    private Long deductF04;

    @Column(name = "DEDUCT_F05")
    private Long deductF05;

    @Column(name = "DEDUCT_F06")
    private Long deductF06;

    @Column(name = "DEDUCT_F07")
    private Long deductF07;

    @Column(name = "DEDUCT_F08")
    private Long deductF08;

    @Column(name = "DEDUCT_F09")
    private Long deductF09;

    @Column(name = "DEDUCT_F10")
    private Long deductF10;

    @Column(name = "DEDUCT_F11")
    private Long deductF11;

    @Column(name = "DEDUCT_F16")
    private Long deductF16;

    @Column(name = "DEDUCT_F17")
    private Long deductF17;

    @Column(name = "DEDUCT_F18")
    private Long deductF18;

    @Column(name = "DEDUCT_F19")
    private Long deductF19;

    @Column(name = "DEDUCT_F20")
    private Long deductF20;

    @Column(name = "DEDUCT_F12")
    private Long deductF12;

    @Column(name = "DEDUCT_F13")
    private Long deductF13;

    @Column(name = "DEDUCT_F14")
    private Long deductF14;

    @Column(name = "DEDUCT_F21")
    private Long deductF21;

    @Column(name = "DEDUCT_F22")
    private Long deductF22;

    @Column(name = "DEDUCT_F23")
    private Long deductF23;

    @Column(name = "DEDUCT_F24")
    private Long deductF24;

    @Column(name = "DEDUCT_F25")
    private Long deductF25;

    @Column(name = "DEDUCT_F15")
    private Long deductF15;

    @Column(name = "BIGO_REMARK", length = 50)
    private String bigoRemark;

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
        private String cdDept;
    }
}