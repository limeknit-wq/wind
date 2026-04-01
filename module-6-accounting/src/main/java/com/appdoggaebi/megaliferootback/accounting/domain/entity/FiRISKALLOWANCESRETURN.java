package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "FI_RISKALLOWANCES_RETURN")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FiRISKALLOWANCESRETURN.Id.class)
public class FiRISKALLOWANCESRETURN {

    @jakarta.persistence.Id
    @Column(name = "BASEYYMM", length = 6)
    private String baseyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @Column(name = "SAVE_DATE", length = 8)
    private String saveDate;

    @Column(name = "PAY_DATE", length = 8)
    private String payDate;

    @Column(name = "WAS_PAYMENT")
    private Long wasPayment;

    @Column(name = "SAVE_AMOUNT")
    private Long saveAmount;

    @Column(name = "RATE_INTEREST", precision = 10, scale = 4)
    private BigDecimal rateInterest;

    @Column(name = "SAVE_INTEREST")
    private Long saveInterest;

    @Column(name = "RETURN_AMOUNT")
    private Long returnAmount;

    @Column(name = "ACCOUNTNUM", length = 20)
    private String accountnum;

    @Column(name = "BANKNAME", length = 30)
    private String bankname;

    @Column(name = "DEPOSITOR", length = 30)
    private String depositor;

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
        private String baseyymm;
        private String cdCompany;
        private String cdBranch;
    }
}