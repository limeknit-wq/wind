package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "FI_RISKALLOWANCES_RETURN_VER2")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FiRISKALLOWANCESRETURNVer2.Id.class)
public class FiRISKALLOWANCESRETURNVer2 {

    @jakarta.persistence.Id
    @Column(name = "BASEYYMM", length = 6)
    private String baseyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @jakarta.persistence.Id
    @Column(name = "PAY_DATE", length = 8)
    private String payDate;

    @jakarta.persistence.Id
    @Column(name = "RISK1_ACCYYMM", length = 6)
    private String risk1Accyymm;

    @jakarta.persistence.Id
    @Column(name = "RISK1_RTNAMT")
    private Long risk1Rtnamt;

    @jakarta.persistence.Id
    @Column(name = "RISK2_ACCYYMM", length = 6)
    private String risk2Accyymm;

    @jakarta.persistence.Id
    @Column(name = "RISK2_RTNAMT")
    private Long risk2Rtnamt;

    @jakarta.persistence.Id
    @Column(name = "RATE_INTEREST", precision = 10, scale = 4)
    private BigDecimal rateInterest;

    @jakarta.persistence.Id
    @Column(name = "SAVE_INTEREST")
    private Long saveInterest;

    @jakarta.persistence.Id
    @Column(name = "RETURN_AMOUNT")
    private Long returnAmount;

    @jakarta.persistence.Id
    @Column(name = "TAX_AMOUNT")
    private Long taxAmount;

    @jakarta.persistence.Id
    @Column(name = "SND_AMOUNT")
    private Long sndAmount;

    @jakarta.persistence.Id
    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @jakarta.persistence.Id
    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @jakarta.persistence.Id
    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @jakarta.persistence.Id
    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

    @Column(name = "ACCOUNTNUM", length = 20)
    private String accountnum;

    @Column(name = "BANKNAME", length = 30)
    private String bankname;

    @Column(name = "DEPOSITOR", length = 30)
    private String depositor;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String baseyymm;
        private String cdCompany;
        private String cdBranch;
        private String payDate;
        private String risk1Accyymm;
        private Long risk1Rtnamt;
        private String risk2Accyymm;
        private Long risk2Rtnamt;
        private BigDecimal rateInterest;
        private Long saveInterest;
        private Long returnAmount;
        private Long taxAmount;
        private Long sndAmount;
        private String noRegist;
        private LocalDateTime dtRegist;
        private String noModify;
        private LocalDateTime dtModify;
    }
}