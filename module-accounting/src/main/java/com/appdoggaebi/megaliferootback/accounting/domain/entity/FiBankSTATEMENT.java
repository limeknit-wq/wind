package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FI_BANK_STATEMENT")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FiBankSTATEMENT.Id.class)
public class FiBankSTATEMENT {

    @jakarta.persistence.Id
    @Column(name = "DT_ENTRY", length = 8)
    private String dtEntry;

    @jakarta.persistence.Id
    @Column(name = "CD_BLGDEPT", length = 10)
    private String cdBlgdept;

    @jakarta.persistence.Id
    @Column(name = "CD_ACCT", length = 10)
    private String cdAcct;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "IM_AMOUNT")
    private Long imAmount;

    @Column(name = "EX_AMOUNT")
    private Long exAmount;

    @Column(name = "BOND_AMOUNT")
    private Long bondAmount;

    @Column(name = "TRANSE_CON", length = 50)
    private String transeCon;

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
        private String dtEntry;
        private String cdBlgdept;
        private String cdAcct;
        private Long seqno;
    }
}