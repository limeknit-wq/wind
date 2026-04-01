package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_PREMIUM_WITHDRAW_ROWDATA")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsPREMIUMWITHDRAWROWDATA.Id.class)
public class IsPREMIUMWITHDRAWROWDATA {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_PAYTYPE", length = 10)
    private String cdPaytype;

    @jakarta.persistence.Id
    @Column(name = "YN_SEND", length = 1)
    private String ynSend;

    @jakarta.persistence.Id
    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "PAYCHASU", length = 3)
    private String paychasu;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "WIL_PAYMENT")
    private Long wilPayment;

    @Column(name = "PRE_OV_PAYMENT")
    private Long preOvPayment;

    @Column(name = "AFTER_OV_PAYMENT")
    private Long afterOvPayment;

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
        private String cdPaytype;
        private String ynSend;
        private String cdCompany;
        private String isrcorpcd;
        private String paychasu;
        private Long seqno;
    }
}