package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_NEWRECEIPTION_DATA")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsNEWRECEIPTIONData.Id.class)
public class IsNEWRECEIPTIONData {

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "CONTACTNO", length = 20)
    private String contactno;

    @Column(name = "APPROV_MON", length = 6)
    private String approvMon;

    @Column(name = "CD_BRANCH_M", length = 10)
    private String cdBranchM;

    @Column(name = "BR_TEAMCODE_M", length = 10)
    private String brTeamcodeM;

    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @Column(name = "JOINCODE", length = 20)
    private String joincode;

    @Column(name = "JOINNAME", length = 30)
    private String joinname;

    @Column(name = "NO_EMP_M", length = 10)
    private String noEmpM;

    @Column(name = "NM_KORNAME_M", length = 30)
    private String nmKornameM;

    @Column(name = "INSURED_AMOUNT")
    private Long insuredAmount;

    @Column(name = "INSURANCEFEE")
    private Long insurancefee;

    @Column(name = "MONNAPAMT")
    private Long monnapamt;

    @Column(name = "CONVERTP")
    private Long convertp;

    @Column(name = "ACC_INSURED_AMOUNT")
    private Long accInsuredAmount;

    @Column(name = "ACC_INSURANCEFEE")
    private Long accInsurancefee;

    @Column(name = "ACC_MONNAPAMT")
    private Long accMonnapamt;

    @Column(name = "ACC_CONVERTP")
    private Long accConvertp;

    @Column(name = "CONTACTDT", length = 8)
    private String contactdt;

    @Column(name = "CONTACTORNM", length = 50)
    private String contactornm;

    @Column(name = "INSURANCENM", length = 100)
    private String insurancenm;

    @Column(name = "RES_CUSTOMER", length = 15)
    private String resCustomer;

    @Column(name = "HPNO1", length = 15)
    private String hpno1;

    @Column(name = "NM_RESADDR1", length = 60)
    private String nmResaddr1;

    @Column(name = "INSURANTNM", length = 50)
    private String insurantnm;

    @Column(name = "INSURANTRES", length = 15)
    private String insurantres;

    @Column(name = "I_TELNUM", length = 15)
    private String iTelnum;

    @Column(name = "I_ADDR1", length = 100)
    private String iAddr1;

    @Column(name = "I_ADDR2", length = 50)
    private String iAddr2;

    @Column(name = "BANKNAME", length = 30)
    private String bankname;

    @Column(name = "ACCOUNTNO", length = 20)
    private String accountno;

    @Column(name = "DEPOSITOR", length = 30)
    private String depositor;

    @Column(name = "TRANSFERDAY", length = 10)
    private String transferday;

    @Column(name = "CON_COMPANY", length = 10)
    private String conCompany;

    @Column(name = "RECEIVE_STS", length = 10)
    private String receiveSts;

    @Column(name = "CONTRACTNO1_OLD", length = 20)
    private String contractno1Old;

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