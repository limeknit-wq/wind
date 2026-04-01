package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "OG_COMPANY_HISTORY")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(OgCOMPANYHISTORY.Id.class)
public class OgCOMPANYHISTORY {

    @jakarta.persistence.Id
    @Column(name = "ENTRY_DT", length = 8)
    private String entryDt;

    @jakarta.persistence.Id
    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "BF_CD_DEPT", length = 10)
    private String bfCdDept;

    @Column(name = "BF_NM_TEXT", length = 50)
    private String bfNmText;

    @Column(name = "BF_NO_INS", length = 15)
    private String bfNoIns;

    @Column(name = "BF_NO_LEGAL", length = 20)
    private String bfNoLegal;

    @Column(name = "BF_NM_ADDR", length = 100)
    private String bfNmAddr;

    @Column(name = "BF_NO_POST", length = 6)
    private String bfNoPost;

    @Column(name = "BF_NM_CHIEF", length = 30)
    private String bfNmChief;

    @Column(name = "BF_NO_HP", length = 20)
    private String bfNoHp;

    @Column(name = "BF_NO_TEL", length = 20)
    private String bfNoTel;

    @Column(name = "BF_NO_FAX", length = 20)
    private String bfNoFax;

    @Column(name = "BF_DT_BIRTH", length = 8)
    private String bfDtBirth;

    @Column(name = "BF_ACCAUTHORITY", length = 1)
    private String bfAccauthority;

    @Column(name = "BF_OPENDT", length = 8)
    private String bfOpendt;

    @Column(name = "BF_CLOSEDT", length = 8)
    private String bfClosedt;

    @Column(name = "BF_YN_USE", length = 1)
    private String bfYnUse;

    @Column(name = "BF_YN_INCOME", length = 1)
    private String bfYnIncome;

    @Column(name = "BF_YN_LEASEDISPLAY", length = 1)
    private String bfYnLeasedisplay;

    @Column(name = "BF_GR_COMPANY", length = 5)
    private String bfGrCompany;

    @Column(name = "BF_CD_OUT_COMPANY", length = 10)
    private String bfCdOutCompany;

    @Column(name = "BF_SOCENT_CHIEF", length = 30)
    private String bfSocentChief;

    @Column(name = "AF_CD_DEPT", length = 10)
    private String afCdDept;

    @Column(name = "AF_NM_TEXT", length = 50)
    private String afNmText;

    @Column(name = "AF_NO_INS", length = 15)
    private String afNoIns;

    @Column(name = "AF_NO_LEGAL", length = 20)
    private String afNoLegal;

    @Column(name = "AF_NM_ADDR", length = 100)
    private String afNmAddr;

    @Column(name = "AF_NO_POST", length = 6)
    private String afNoPost;

    @Column(name = "AF_NM_CHIEF", length = 30)
    private String afNmChief;

    @Column(name = "AF_NO_HP", length = 20)
    private String afNoHp;

    @Column(name = "AF_NO_TEL", length = 20)
    private String afNoTel;

    @Column(name = "AF_NO_FAX", length = 20)
    private String afNoFax;

    @Column(name = "AF_DT_BIRTH", length = 8)
    private String afDtBirth;

    @Column(name = "AF_ACCAUTHORITY", length = 1)
    private String afAccauthority;

    @Column(name = "AF_OPENDT", length = 8)
    private String afOpendt;

    @Column(name = "AF_CLOSEDT", length = 8)
    private String afClosedt;

    @Column(name = "AF_YN_USE", length = 1)
    private String afYnUse;

    @Column(name = "AF_YN_INCOME", length = 1)
    private String afYnIncome;

    @Column(name = "AF_YN_LEASEDISPLAY", length = 1)
    private String afYnLeasedisplay;

    @Column(name = "AF_GR_COMPANY", length = 5)
    private String afGrCompany;

    @Column(name = "AF_CD_OUT_COMPANY", length = 10)
    private String afCdOutCompany;

    @Column(name = "AF_SOCENT_CHIEF", length = 20)
    private String afSocentChief;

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
        private String entryDt;
        private String cdCompany;
        private Long seqno;
    }
}