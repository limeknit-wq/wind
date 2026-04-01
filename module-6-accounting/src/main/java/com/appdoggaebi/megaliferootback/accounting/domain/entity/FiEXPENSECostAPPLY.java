package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FI_EXPENSE_COST_APPLY")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FiEXPENSECostAPPLY.Id.class)
public class FiEXPENSECostAPPLY {

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @jakarta.persistence.Id
    @Column(name = "APP_DATE", length = 8)
    private String appDate;

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @Column(name = "PAYCHASU")
    private Integer paychasu;

    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @Column(name = "APP_NO_EMP", length = 10)
    private String appNoEmp;

    @Column(name = "APP_NM_KORNAME", length = 30)
    private String appNmKorname;

    @Column(name = "APP_AMOUNT")
    private Long appAmount;

    @Column(name = "ACCOUNTNUM", length = 20)
    private String accountnum;

    @Column(name = "DEPOSITOR", length = 30)
    private String depositor;

    @Column(name = "BANKNM", length = 30)
    private String banknm;

    @Column(name = "APP_STATUS", length = 10)
    private String appStatus;

    @Column(name = "APP_BIGO", length = 100)
    private String appBigo;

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
        private String appDate;
        private String cdBranch;
    }
}