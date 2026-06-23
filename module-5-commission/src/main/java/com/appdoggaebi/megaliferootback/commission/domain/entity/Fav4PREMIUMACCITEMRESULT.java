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
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "FAV4_PREMIUM_ACCITEM_RESULT")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav4PREMIUMACCITEMRESULT.Id.class)
public class Fav4PREMIUMACCITEMRESULT {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @jakarta.persistence.Id
    @Column(name = "ACCITEMCODE", length = 10)
    private String accitemcode;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "ACCITEMNAME", length = 30)
    private String accitemname;

    @Column(name = "NM_KORNAME", length = 30)
    private String nmKorname;

    @Column(name = "REC_COUNT")
    private Integer recCount;

    @Column(name = "CVT_AMOUNT")
    private Long cvtAmount;

    @Column(name = "K_PREMIUM")
    private Long kPremium;

    @Column(name = "PAY_RATE", precision = 10, scale = 4)
    private BigDecimal payRate;

    @Column(name = "CAL_AMOUNT")
    private Long calAmount;

    @Column(name = "ADD_AMOUNT")
    private Long addAmount;

    @Column(name = "PAY_AMOUNT")
    private Long payAmount;

    @Column(name = "TAX_YN", length = 1)
    private String taxYn;

    @Column(name = "DDT_YN", length = 1)
    private String ddtYn;

    @Column(name = "CONTRACT_LIST", columnDefinition = "nvarchar(max)")
    private String contractList;

    @Column(name = "USE_YN", length = 1)
    private String useYn;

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
        private String accitemcode;
        private Long seqno;
    }
}