package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_ACCCOMPANYCLASS")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsACCCOMPANYCLASS.Id.class)
public class IsACCCOMPANYCLASS {

    @jakarta.persistence.Id
    @Column(name = "DT_REORG", length = 6)
    private String dtReorg;

    @jakarta.persistence.Id
    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @Column(name = "CD_OUT_COMPANY", length = 10)
    private String cdOutCompany;

    @Column(name = "NM_TEXT", length = 50)
    private String nmText;

    @Column(name = "NM_COMPANY", length = 50)
    private String nmCompany;

    @Column(name = "NM_COMPANY_CH", length = 50)
    private String nmCompanyCh;

    @Column(name = "NM_COMPANY_EN", length = 50)
    private String nmCompanyEn;

    @Column(name = "GB_COMPANY", length = 10)
    private String gbCompany;

    @Column(name = "CD_REGION", length = 10)
    private String cdRegion;

    @Column(name = "BJ_COMPANY", length = 50)
    private String bjCompany;

    @Column(name = "NO_INS", length = 15)
    private String noIns;

    @Column(name = "NO_LEGAL", length = 20)
    private String noLegal;

    @Column(name = "NM_ADDR", length = 100)
    private String nmAddr;

    @Column(name = "NM_ADDR_CH", length = 100)
    private String nmAddrCh;

    @Column(name = "NM_ADDR_EN", length = 100)
    private String nmAddrEn;

    @Column(name = "NO_POST", length = 6)
    private String noPost;

    @Column(name = "NM_CHIEF", length = 30)
    private String nmChief;

    @Column(name = "NM_CHIEF_CH", length = 30)
    private String nmChiefCh;

    @Column(name = "NM_CHIEF_EN", length = 30)
    private String nmChiefEn;

    @Column(name = "NO_HP", length = 20)
    private String noHp;

    @Column(name = "NO_TEL", length = 20)
    private String noTel;

    @Column(name = "NO_FAX", length = 20)
    private String noFax;

    @Column(name = "DT_BIRTH", length = 8)
    private String dtBirth;

    @Column(name = "NM_TYPE", length = 30)
    private String nmType;

    @Column(name = "NM_ITEM", length = 30)
    private String nmItem;

    @Column(name = "YN_BS", length = 1)
    private String ynBs;

    @Column(name = "CD_TAXOFFICE", length = 3)
    private String cdTaxoffice;

    @Column(name = "NM_TAXOFFICE", length = 30)
    private String nmTaxoffice;

    @Column(name = "CLERKNM", length = 30)
    private String clerknm;

    @Column(name = "CLERKTEL", length = 20)
    private String clerktel;

    @Column(name = "ACCAUTHORITY", length = 1)
    private String accauthority;

    @Column(name = "ACCMETHOD", length = 10)
    private String accmethod;

    @Column(name = "OPENDT", length = 8)
    private String opendt;

    @Column(name = "CLOSEDT", length = 8)
    private String closedt;

    @Column(name = "YN_CONTRACT", length = 1)
    private String ynContract;

    @Column(name = "NO_SOCIETY", length = 10)
    private String noSociety;

    @Column(name = "SOCENT_CHIEF", length = 30)
    private String socentChief;

    @Column(name = "NO_USESEAL", length = 10)
    private String noUseseal;

    @Column(name = "YN_USE", length = 1)
    private String ynUse;

    @Column(name = "YN_INCOME", length = 1)
    private String ynIncome;

    @Column(name = "YN_LEASEDISPLAY", length = 1)
    private String ynLeasedisplay;

    @Column(name = "NO_SORT")
    private Integer noSort;

    @Column(name = "NO_SORT2")
    private Integer noSort2;

    @Column(name = "GR_COMPANY", length = 5)
    private String grCompany;

    @Column(name = "EVAL_RATE", precision = 10, scale = 4)
    private BigDecimal evalRate;

    @Column(name = "YN_INDEMNITY", length = 1)
    private String ynIndemnity;

    @Column(name = "SALES_YYMM", length = 6)
    private String salesYymm;

    @Column(name = "CD_AREAZONE", length = 10)
    private String cdAreazone;

    @Column(name = "NM_FULLNAME", length = 100)
    private String nmFullname;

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
        private String dtReorg;
        private String cdCompany;
    }
}