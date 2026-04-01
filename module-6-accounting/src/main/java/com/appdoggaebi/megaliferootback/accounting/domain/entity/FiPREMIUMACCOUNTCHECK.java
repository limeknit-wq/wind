package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FI_PREMIUM_ACCOUNT_CHECK")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FiPREMIUMACCOUNTCHECK.Id.class)
public class FiPREMIUMACCOUNTCHECK {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_DIVISION", length = 10)
    private String cdDivision;

    @Column(name = "BR_PREPAY")
    private Long brPrepay;

    @Column(name = "BR_LASTPAY")
    private Long brLastpay;

    @Column(name = "BR_PAYTOTAL")
    private Long brPaytotal;

    @Column(name = "FP_PAYTOTAL")
    private Long fpPaytotal;

    @Column(name = "FP_SENDTOTAL")
    private Long fpSendtotal;

    @Column(name = "SD_PAYTOTAL")
    private Long sdPaytotal;

    @Column(name = "BR_HOLDOFFAMT")
    private Long brHoldoffamt;

    @Column(name = "BO_HOLDOFFAMT")
    private Long boHoldoffamt;

    @Column(name = "BR_BALANCE")
    private Long brBalance;

    @Column(name = "SD_BALANCE")
    private Long sdBalance;

    @Column(name = "FP_SENDDATE", length = 8)
    private String fpSenddate;

    @Column(name = "BR_SENDDATE", length = 8)
    private String brSenddate;

    @Column(name = "BR_ACCOUNTNUM", length = 20)
    private String brAccountnum;

    @Column(name = "BR_DEPOSITOR", length = 30)
    private String brDepositor;

    @Column(name = "BR_BANKNM", length = 30)
    private String brBanknm;

    @Column(name = "ETC_REMARK", length = 50)
    private String etcRemark;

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
        private String cdDivision;
    }
}