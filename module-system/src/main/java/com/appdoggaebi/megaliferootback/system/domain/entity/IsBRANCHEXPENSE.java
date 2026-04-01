package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_BRANCHEXPENSE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsBRANCHEXPENSE.Id.class)
public class IsBRANCHEXPENSE {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @jakarta.persistence.Id
    @Column(name = "PAYCHASU")
    private Integer paychasu;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "GB_EXPENSE", length = 10)
    private String gbExpense;

    @Column(name = "BRANCHEXPENSE")
    private Long branchexpense;

    @Column(name = "ACCOUNTNUM", length = 20)
    private String accountnum;

    @Column(name = "DEPOSITOR", length = 30)
    private String depositor;

    @Column(name = "BANKNM", length = 30)
    private String banknm;

    @Column(name = "NOTE", length = 100)
    private String note;

    @Column(name = "BIGO", length = 50)
    private String bigo;

    @Column(name = "ST_EXPENSE", length = 10)
    private String stExpense;

    @Column(name = "GB_CREATE", length = 10)
    private String gbCreate;

    @Column(name = "APPLY_SEQNO")
    private Long applySeqno;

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
        private Integer paychasu;
        private Long seqno;
    }
}