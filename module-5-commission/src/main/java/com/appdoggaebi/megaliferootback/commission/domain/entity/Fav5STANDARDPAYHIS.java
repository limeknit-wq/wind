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
@Table(name = "FAV5_STANDARD_PAYHIS")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav5STANDARDPAYHIS.Id.class)
public class Fav5STANDARDPAYHIS {

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "CONTACTNO", length = 20)
    private String contactno;

    @Column(name = "PAIDTIMES")
    private Integer paidtimes;

    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @Column(name = "KAPPLY_YYMM", length = 6)
    private String kapplyYymm;

    @Column(name = "ADT_PREMIUM")
    private Long adtPremium;

    @Column(name = "K_RATE", precision = 10, scale = 4)
    private BigDecimal kRate;

    @Column(name = "K_PREMIUM")
    private Long kPremium;

    @Column(name = "CONTRACT_ST", length = 10)
    private String contractSt;

    @Column(name = "RTN_ACCYYMM", length = 6)
    private String rtnAccyymm;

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
        private String cdBranch;
        private String noEmp;
        private String isrcorpcd;
        private String contactno;
    }
}