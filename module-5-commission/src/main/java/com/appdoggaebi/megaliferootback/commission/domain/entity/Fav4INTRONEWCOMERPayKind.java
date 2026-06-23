package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.IdClass;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FAV4_INTRO_NEWCOMER_PAY_KIND")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav4INTRONEWCOMERPayKind.Id.class)
public class Fav4INTRONEWCOMERPayKind {

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @jakarta.persistence.Id
    @Column(name = "ACCITEMCODE", length = 10)
    private String accitemcode;

    @jakarta.persistence.Id
    @Column(name = "CD_PAYTYPE", length = 10)
    private String cdPaytype;

    @Column(name = "ACCITEMNAME", length = 30)
    private String accitemname;

    @Column(name = "GROUP_TYPE", length = 10)
    private String groupType;

    @Column(name = "GROUP_AMT", length = 10)
    private String groupAmt;

    @Column(name = "GROUP_ISR", length = 10)
    private String groupIsr;

    @Column(name = "APPLY_YN", length = 1)
    private String applyYn;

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
        private String cdDept;
        private String accitemcode;
        private String cdPaytype;
    }
}