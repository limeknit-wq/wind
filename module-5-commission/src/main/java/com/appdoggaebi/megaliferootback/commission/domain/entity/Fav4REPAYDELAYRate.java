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
@Table(name = "FAV4_REPAY_DELAY_RATE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav4REPAYDELAYRate.Id.class)
public class Fav4REPAYDELAYRate {

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @jakarta.persistence.Id
    @Column(name = "GNR_RATE", precision = 10, scale = 4)
    private BigDecimal gnrRate;

    @jakarta.persistence.Id
    @Column(name = "GNR_RETURN_RATE", precision = 10, scale = 4)
    private BigDecimal gnrReturnRate;

    @jakarta.persistence.Id
    @Column(name = "ONETIME_RATE", precision = 10, scale = 4)
    private BigDecimal onetimeRate;

    @jakarta.persistence.Id
    @Column(name = "YN_LEADEROR", length = 1)
    private String ynLeaderor;

    @jakarta.persistence.Id
    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @jakarta.persistence.Id
    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @jakarta.persistence.Id
    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @jakarta.persistence.Id
    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

    @Column(name = "KAPPLY_YYMM", length = 6)
    private String kapplyYymm;

    @Column(name = "SAPPLY_YYMM", length = 6)
    private String sapplyYymm;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String cdDept;
        private BigDecimal gnrRate;
        private BigDecimal gnrReturnRate;
        private BigDecimal onetimeRate;
        private String ynLeaderor;
        private String noRegist;
        private LocalDateTime dtRegist;
        private String noModify;
        private LocalDateTime dtModify;
    }
}