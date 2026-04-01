package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FAV5_ACCOUNT_HOLDING")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav5ACCOUNTHOLDING.Id.class)
public class Fav5ACCOUNTHOLDING {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "NM_KORNAME", length = 30)
    private String nmKorname;

    @Column(name = "HOLD_REASON", length = 100)
    private String holdReason;

    @Column(name = "CD_APPROVE", length = 10)
    private String cdApprove;

    @Column(name = "ID_APPROVE", length = 10)
    private String idApprove;

    @Column(name = "CANCEL_REASON", length = 100)
    private String cancelReason;

    @Column(name = "AFTER_RESULT", length = 100)
    private String afterResult;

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
        private String cdBranch;
        private String noEmp;
    }
}