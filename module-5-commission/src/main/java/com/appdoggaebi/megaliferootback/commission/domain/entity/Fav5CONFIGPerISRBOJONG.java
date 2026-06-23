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
@Table(name = "FAV5_CONFIG_PER_ISRBOJONG")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav5CONFIGPerISRBOJONG.Id.class)
public class Fav5CONFIGPerISRBOJONG {

    @jakarta.persistence.Id
    @Column(name = "DT_REORG", length = 6)
    private String dtReorg;

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "BOJONG_CODE", length = 10)
    private String bojongCode;

    @Column(name = "CD_PAYTYPE", length = 10)
    private String cdPaytype;

    @Column(name = "CD_DIVTYPE", length = 10)
    private String cdDivtype;

    @Column(name = "CVT_GUBUN", length = 10)
    private String cvtGubun;

    @Column(name = "K_RATE", precision = 10, scale = 4)
    private BigDecimal kRate;

    @Column(name = "DELAY_RATE", precision = 10, scale = 4)
    private BigDecimal delayRate;

    @Column(name = "REPAY_RATE", precision = 10, scale = 4)
    private BigDecimal repayRate;

    @Column(name = "ISRCVT_RATE", precision = 10, scale = 4)
    private BigDecimal isrcvtRate;

    @Column(name = "YN_OVERPREMIUM", length = 1)
    private String ynOverpremium;

    @Column(name = "YN_PERFORMANCE", length = 1)
    private String ynPerformance;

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
        private String dtReorg;
        private String cdDept;
        private String isrcorpcd;
        private String bojongCode;
    }
}