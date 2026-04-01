package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_NEWGENERALFIRE_DATA")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsNEWGENERALFIREData.Id.class)
public class IsNEWGENERALFIREData {

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "CONTACTNO", length = 20)
    private String contactno;

    @Column(name = "APPROV_MON", length = 6)
    private String approvMon;

    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @Column(name = "CD_BRANCH_M", length = 10)
    private String cdBranchM;

    @Column(name = "BR_TEAMCODE_M", length = 10)
    private String brTeamcodeM;

    @Column(name = "JOINCODE_M", length = 20)
    private String joincodeM;

    @Column(name = "NO_EMP_M", length = 10)
    private String noEmpM;

    @Column(name = "NM_KORNAME_M", length = 30)
    private String nmKornameM;

    @Column(name = "GOODSCODE", length = 20)
    private String goodscode;

    @Column(name = "INSURANCENM", length = 100)
    private String insurancenm;

    @Column(name = "INSURANCEFEE")
    private Long insurancefee;

    @Column(name = "CONTACTDT", length = 8)
    private String contactdt;

    @Column(name = "CONTACTORNM", length = 50)
    private String contactornm;

    @Column(name = "PAIDMETHOD", length = 10)
    private String paidmethod;

    @Column(name = "RECEIPTDT", length = 8)
    private String receiptdt;

    @Column(name = "PAIDCOUNT")
    private Integer paidcount;

    @Column(name = "BOJONG_CODE", length = 10)
    private String bojongCode;

    @Column(name = "ENDORSEMENT", length = 20)
    private String endorsement;

    @Column(name = "RECEIVE_STS", length = 10)
    private String receiveSts;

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
        private String contactno;
    }
}