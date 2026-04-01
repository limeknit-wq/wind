package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_WITHHOLDINGTAX")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsWITHHOLDINGTAX.Id.class)
public class IsWITHHOLDINGTAX {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "PAYCHASU", length = 3)
    private String paychasu;

    @Column(name = "WIL_PAYMENT")
    private Long wilPayment;

    @Column(name = "CAPITALRATE", precision = 10, scale = 4)
    private BigDecimal capitalrate;

    @Column(name = "CAPITALAMOUNT")
    private Long capitalamount;

    @Column(name = "PROPORRATE", precision = 10, scale = 4)
    private BigDecimal proporrate;

    @Column(name = "PROPORAMOUNT")
    private Long proporamount;

    @Column(name = "EXPENSERATE", precision = 10, scale = 4)
    private BigDecimal expenserate;

    @Column(name = "EXPENSEAMOUNT")
    private Long expenseamount;

    @Column(name = "RESERVERATE", precision = 10, scale = 4)
    private BigDecimal reserverate;

    @Column(name = "RESERVEAMOUNT")
    private Long reserveamount;

    @Column(name = "TAXRATE", precision = 10, scale = 4)
    private BigDecimal taxrate;

    @Column(name = "TAXAMOUNT")
    private Long taxamount;

    @Column(name = "OPEREXPENSE")
    private Long operexpense;

    @Column(name = "SYSTEMEXPENSE")
    private Long systemexpense;

    @Column(name = "BRANCHEXPENSE")
    private Long branchexpense;

    @Column(name = "ETC_DEMP1")
    private Long etcDemp1;

    @Column(name = "ETC_DEMP2")
    private Long etcDemp2;

    @Column(name = "LOANRATE", precision = 10, scale = 4)
    private BigDecimal loanrate;

    @Column(name = "LOANAMOUNT")
    private Long loanamount;

    @Column(name = "EVAL_DOWNRATE", precision = 10, scale = 4)
    private BigDecimal evalDownrate;

    @Column(name = "EVAL_DOWNAMOUNT")
    private Long evalDownamount;

    @Column(name = "WAS_PAYMENT")
    private Long wasPayment;

    @Column(name = "ACCOUNTNUM", length = 20)
    private String accountnum;

    @Column(name = "DEPOSITOR", length = 30)
    private String depositor;

    @Column(name = "BANKNM", length = 30)
    private String banknm;

    @Column(name = "RETURNAMOUNT")
    private Long returnamount;

    @Column(name = "RESERVERATE1", precision = 10, scale = 4)
    private BigDecimal reserverate1;

    @Column(name = "RESERVEAMOUNT1")
    private Long reserveamount1;

    @Column(name = "RECRUITRATE", precision = 10, scale = 4)
    private BigDecimal recruitrate;

    @Column(name = "RECRUITAMOUNT")
    private Long recruitamount;

    @Column(name = "INTRODUCTION")
    private Long introduction;

    @Column(name = "DISCHARGE")
    private Long discharge;

    @Column(name = "CD_OUT_COMPANY", length = 50)
    private String cdOutCompany;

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
        private String isrcorpcd;
        private String paychasu;
    }
}