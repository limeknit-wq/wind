package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_WITHHOLDINGFILE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsWITHHOLDINGFILE.Id.class)
public class IsWITHHOLDINGFILE {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "NM_REGISTER", length = 50)
    private String nmRegister;

    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @Column(name = "NM_BRANCH", length = 50)
    private String nmBranch;

    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "NM_EMP", length = 30)
    private String nmEmp;

    @Column(name = "NO_RES", length = 20)
    private String noRes;

    @Column(name = "ADDRESS", length = 100)
    private String address;

    @Column(name = "TOTALAMT")
    private Long totalamt;

    @Column(name = "FIX_AMOUNT")
    private Long fixAmount;

    @Column(name = "RISKSUF_AMOUNT", columnDefinition = "nchar(10)")
    private String risksufAmount;

    @Column(name = "ISR101AMT")
    private Long isr101amt;

    @Column(name = "ISR102AMT")
    private Long isr102amt;

    @Column(name = "ISR103AMT")
    private Long isr103amt;

    @Column(name = "ISR104AMT")
    private Long isr104amt;

    @Column(name = "ISR105AMT")
    private Long isr105amt;

    @Column(name = "ISR106AMT")
    private Long isr106amt;

    @Column(name = "ISR107AMT")
    private Long isr107amt;

    @Column(name = "ISR108AMT")
    private Long isr108amt;

    @Column(name = "ISR109AMT")
    private Long isr109amt;

    @Column(name = "ISR110AMT")
    private Long isr110amt;

    @Column(name = "ISR111AMT")
    private Long isr111amt;

    @Column(name = "ISR112AMT")
    private Long isr112amt;

    @Column(name = "ISR113AMT")
    private Long isr113amt;

    @Column(name = "ISR114AMT")
    private Long isr114amt;

    @Column(name = "ISR115AMT")
    private Long isr115amt;

    @Column(name = "ISR116AMT")
    private Long isr116amt;

    @Column(name = "ISR201AMT")
    private Long isr201amt;

    @Column(name = "ISR202AMT")
    private Long isr202amt;

    @Column(name = "ISR203AMT")
    private Long isr203amt;

    @Column(name = "ISR204AMT")
    private Long isr204amt;

    @Column(name = "ISR205AMT")
    private Long isr205amt;

    @Column(name = "ISR206AMT")
    private Long isr206amt;

    @Column(name = "ISR207AMT")
    private Long isr207amt;

    @Column(name = "ISR208AMT")
    private Long isr208amt;

    @Column(name = "ISR209AMT")
    private Long isr209amt;

    @Column(name = "ISR210AMT")
    private Long isr210amt;

    @Column(name = "ISR211AMT")
    private Long isr211amt;

    @Column(name = "CARAMT")
    private Long caramt;

    @Column(name = "ISR997AMT")
    private Long isr997amt;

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
        private String accyymm;
        private String cdCompany;
        private Long seqno;
    }
}