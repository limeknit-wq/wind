package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_ORIGINCONTACT")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsORIGINCONTACT.Id.class)
public class IsORIGINCONTACT {

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "CONTACTNO", length = 20)
    private String contactno;

    @Column(name = "CONTACTDT", length = 8)
    private String contactdt;

    @Column(name = "CONTACTENDDT", length = 8)
    private String contactenddt;

    @Column(name = "CONTRACTGBN", length = 10)
    private String contractgbn;

    @Column(name = "BOJONG_CODE", length = 10)
    private String bojongCode;

    @Column(name = "BOJONG_DETAIL", length = 10)
    private String bojongDetail;

    @Column(name = "PARTCD", length = 10)
    private String partcd;

    @Column(name = "GOODSCODE", length = 20)
    private String goodscode;

    @Column(name = "INSURANCENM", length = 100)
    private String insurancenm;

    @Column(name = "PAIDMETHOD", length = 10)
    private String paidmethod;

    @Column(name = "COLLECTMETHODS", length = 20)
    private String collectmethods;

    @Column(name = "NAPCODE")
    private Integer napcode;

    @Column(name = "INSURTERM", length = 20)
    private String insurterm;

    @Column(name = "ENDTERM", length = 20)
    private String endterm;

    @Column(name = "EXTINCTIONDT", length = 8)
    private String extinctiondt;

    @Column(name = "NEXTTIMES")
    private Integer nexttimes;

    @Column(name = "LASTPAIDTIMES")
    private Long lastpaidtimes;

    @Column(name = "RECEIPTDT", length = 8)
    private String receiptdt;

    @Column(name = "LASTPAIDYYMM", length = 8)
    private String lastpaidyymm;

    @Column(name = "KEEPSTATUS", length = 30)
    private String keepstatus;

    @Column(name = "PAIDCOUNT")
    private Integer paidcount;

    @Column(name = "CONTACTSTATUS", length = 20)
    private String contactstatus;

    @Column(name = "ISRCORP_STATUS", length = 50)
    private String isrcorpStatus;

    @Column(name = "BRINPUT_STATUS", length = 10)
    private String brinputStatus;

    @Column(name = "INSURED_AMOUNT")
    private Long insuredAmount;

    @Column(name = "FIRSTINSURANCE")
    private Long firstinsurance;

    @Column(name = "ORGINSURANCE")
    private Long orginsurance;

    @Column(name = "INSURANCEFEE")
    private Long insurancefee;

    @Column(name = "MONNAPAMT")
    private Long monnapamt;

    @Column(name = "MONCVTFEE")
    private Long moncvtfee;

    @Column(name = "FIRSTYEARAMT")
    private Long firstyearamt;

    @Column(name = "SECONDYEARAMT")
    private Long secondyearamt;

    @Column(name = "THIRDYEARAMT")
    private Long thirdyearamt;

    @Column(name = "CONVERTFEE")
    private Long convertfee;

    @Column(name = "JOINCODE", length = 20)
    private String joincode;

    @Column(name = "DELEGATEMPNO", length = 10)
    private String delegatempno;

    @Column(name = "ORIGINJOINCODE", length = 20)
    private String originjoincode;

    @Column(name = "ORIGINEMPNO", length = 10)
    private String originempno;

    @Column(name = "RCVJOINCODE", length = 20)
    private String rcvjoincode;

    @Column(name = "RCVEMPNO", length = 10)
    private String rcvempno;

    @Column(name = "JOINOFFICECODE", length = 20)
    private String joinofficecode;

    @Column(name = "JOINOFFICENM", length = 50)
    private String joinofficenm;

    @Column(name = "RCVOFFICECODE", length = 20)
    private String rcvofficecode;

    @Column(name = "RCVOFFICENM", length = 50)
    private String rcvofficenm;

    @Column(name = "NO_CUSTOMER")
    private Long noCustomer;

    @Column(name = "CONTACTORNM", length = 30)
    private String contactornm;

    @Column(name = "CONTACTORRES", length = 15)
    private String contactorres;

    @Column(name = "C_TELNUM", length = 20)
    private String cTelnum;

    @Column(name = "C_POST", length = 6)
    private String cPost;

    @Column(name = "C_ADDR1", length = 60)
    private String cAddr1;

    @Column(name = "C_ADDR2", length = 50)
    private String cAddr2;

    @Column(name = "JUP_NO_CUSTOMER")
    private Long jupNoCustomer;

    @Column(name = "INSUREDNM", length = 50)
    private String insurednm;

    @Column(name = "INSUREDRES", length = 15)
    private String insuredres;

    @Column(name = "I_TELNUM", length = 20)
    private String iTelnum;

    @Column(name = "I_JOB", length = 50)
    private String iJob;

    @Column(name = "JUP_RELSHIP", length = 20)
    private String jupRelship;

    @Column(name = "TRANSFERDAY", length = 10)
    private String transferday;

    @Column(name = "BANKNM", length = 30)
    private String banknm;

    @Column(name = "ACCOUNTNUM", length = 30)
    private String accountnum;

    @Column(name = "DEPOSITOR", length = 30)
    private String depositor;

    @Column(name = "DEPOSITORRES", length = 15)
    private String depositorres;

    @Column(name = "REBORNDT", length = 10)
    private String reborndt;

    @Column(name = "REBORNINSURE")
    private Long reborninsure;

    @Column(name = "REBORNORGCD", length = 10)
    private String rebornorgcd;

    @Column(name = "REBORNEMPNO", length = 10)
    private String rebornempno;

    @Column(name = "REBORNPAY")
    private Long rebornpay;

    @Column(name = "TRANSCONYN", length = 1)
    private String transconyn;

    @Column(name = "PAYFROMYM", length = 6)
    private String payfromym;

    @Column(name = "PAYTOYM", length = 6)
    private String paytoym;

    @Column(name = "TRANCONGBN", length = 10)
    private String trancongbn;

    @Column(name = "HAEYAKDT", length = 8)
    private String haeyakdt;

    @Column(name = "HAEYAKYM", length = 6)
    private String haeyakym;

    @Column(name = "HAEYAKPAY")
    private Long haeyakpay;

    @Column(name = "PAYADDEDYN", length = 1)
    private String payaddedyn;

    @Column(name = "ENDORSEMENT", length = 20)
    private String endorsement;

    @Column(name = "RECEIVE_STS", length = 10)
    private String receiveSts;

    @Column(name = "CONTRACTNO1_OLD", length = 20)
    private String contractno1Old;

    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @Column(name = "ETC_MEMO", length = 50)
    private String etcMemo;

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