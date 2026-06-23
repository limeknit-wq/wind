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
@Table(name = "FAV5_CAR_PAY_RATE_VER2")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav5CarPayRateVer2.Id.class)
public class Fav5CarPayRateVer2 {

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "CD_MULGUN", length = 10)
    private String cdMulgun;

    @jakarta.persistence.Id
    @Column(name = "CD_MULGUN_DTL", length = 10)
    private String cdMulgunDtl;

    @Column(name = "PAY_RATE1", precision = 10, scale = 4)
    private BigDecimal payRate1;

    @Column(name = "PAY_RATE2", precision = 10, scale = 4)
    private BigDecimal payRate2;

    @Column(name = "BIGO", length = 300)
    private String bigo;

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
        private String cdDept;
        private String isrcorpcd;
        private String cdMulgun;
        private String cdMulgunDtl;
    }
}