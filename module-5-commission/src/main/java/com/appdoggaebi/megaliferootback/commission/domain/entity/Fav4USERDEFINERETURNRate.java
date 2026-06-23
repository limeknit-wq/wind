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
@Table(name = "FAV4_USERDEFINE_RETURN_RATE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav4USERDEFINERETURNRate.Id.class)
public class Fav4USERDEFINERETURNRate {

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @jakarta.persistence.Id
    @Column(name = "CD_PAYTYPE", length = 10)
    private String cdPaytype;

    @Column(name = "RATE01", precision = 10, scale = 4)
    private BigDecimal rate01;

    @Column(name = "RATE02", precision = 10, scale = 4)
    private BigDecimal rate02;

    @Column(name = "RATE03", precision = 10, scale = 4)
    private BigDecimal rate03;

    @Column(name = "RATE04", precision = 10, scale = 4)
    private BigDecimal rate04;

    @Column(name = "RATE05", precision = 10, scale = 4)
    private BigDecimal rate05;

    @Column(name = "RATE06", precision = 10, scale = 4)
    private BigDecimal rate06;

    @Column(name = "RATE07", precision = 10, scale = 4)
    private BigDecimal rate07;

    @Column(name = "RATE08", precision = 10, scale = 4)
    private BigDecimal rate08;

    @Column(name = "RATE09", precision = 10, scale = 4)
    private BigDecimal rate09;

    @Column(name = "RATE10", precision = 10, scale = 4)
    private BigDecimal rate10;

    @Column(name = "RATE11", precision = 10, scale = 4)
    private BigDecimal rate11;

    @Column(name = "RATE12", precision = 10, scale = 4)
    private BigDecimal rate12;

    @Column(name = "RATE13", precision = 10, scale = 4)
    private BigDecimal rate13;

    @Column(name = "RATE14", precision = 10, scale = 4)
    private BigDecimal rate14;

    @Column(name = "RATE15", precision = 10, scale = 4)
    private BigDecimal rate15;

    @Column(name = "RATE16", precision = 10, scale = 4)
    private BigDecimal rate16;

    @Column(name = "RATE17", precision = 10, scale = 4)
    private BigDecimal rate17;

    @Column(name = "RATE18", precision = 10, scale = 4)
    private BigDecimal rate18;

    @Column(name = "RATE19", precision = 10, scale = 4)
    private BigDecimal rate19;

    @Column(name = "RATE20", precision = 10, scale = 4)
    private BigDecimal rate20;

    @Column(name = "RATE21", precision = 10, scale = 4)
    private BigDecimal rate21;

    @Column(name = "RATE22", precision = 10, scale = 4)
    private BigDecimal rate22;

    @Column(name = "RATE23", precision = 10, scale = 4)
    private BigDecimal rate23;

    @Column(name = "RATE24", precision = 10, scale = 4)
    private BigDecimal rate24;

    @Column(name = "RATE25", precision = 10, scale = 4)
    private BigDecimal rate25;

    @Column(name = "RATE26", precision = 10, scale = 4)
    private BigDecimal rate26;

    @Column(name = "RATE27", precision = 10, scale = 4)
    private BigDecimal rate27;

    @Column(name = "RATE28", precision = 10, scale = 4)
    private BigDecimal rate28;

    @Column(name = "RATE29", precision = 10, scale = 4)
    private BigDecimal rate29;

    @Column(name = "RATE30", precision = 10, scale = 4)
    private BigDecimal rate30;

    @Column(name = "RATE31", precision = 10, scale = 4)
    private BigDecimal rate31;

    @Column(name = "RATE32", precision = 10, scale = 4)
    private BigDecimal rate32;

    @Column(name = "RATE33", precision = 10, scale = 4)
    private BigDecimal rate33;

    @Column(name = "RATE34", precision = 10, scale = 4)
    private BigDecimal rate34;

    @Column(name = "RATE35", precision = 10, scale = 4)
    private BigDecimal rate35;

    @Column(name = "RATE36", precision = 10, scale = 4)
    private BigDecimal rate36;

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
        private String cdPaytype;
    }
}