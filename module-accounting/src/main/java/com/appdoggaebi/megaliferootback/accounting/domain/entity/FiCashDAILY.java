package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FI_CASH_DAILY")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FiCashDAILY.Id.class)
public class FiCashDAILY {

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @jakarta.persistence.Id
    @Column(name = "DT_ENTRY", length = 8)
    private String dtEntry;

    @jakarta.persistence.Id
    @Column(name = "NM_SUMMARY", length = 30)
    private String nmSummary;

    @Column(name = "NM_ITEM", length = 30)
    private String nmItem;

    @Column(name = "NM_CUSTOMER", length = 50)
    private String nmCustomer;

    @Column(name = "IM_AMOUNT")
    private Long imAmount;

    @Column(name = "EX_AMOUNT")
    private Long exAmount;

    @Column(name = "BIGO", length = 50)
    private String bigo;

    @Column(name = "CD_ACC_D", length = 10)
    private String cdAccD;

    @Column(name = "CD_ACC_C", length = 10)
    private String cdAccC;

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
        private Long seqno;
        private String dtEntry;
        private String nmSummary;
    }
}