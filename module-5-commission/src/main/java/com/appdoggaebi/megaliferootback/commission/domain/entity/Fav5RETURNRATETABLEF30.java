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
@Table(name = "FAV5_RETURNRATE_TABLE_F30")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav5RETURNRATETABLEF30.Id.class)
public class Fav5RETURNRATETABLEF30 {

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @jakarta.persistence.Id
    @Column(name = "CD_PAYTYPE", length = 20)
    private String cdPaytype;

    @jakarta.persistence.Id
    @Column(name = "RATE01", precision = 10, scale = 4)
    private BigDecimal rate01;

    @jakarta.persistence.Id
    @Column(name = "RATE02", precision = 10, scale = 4)
    private BigDecimal rate02;

    @jakarta.persistence.Id
    @Column(name = "RATE03", precision = 10, scale = 4)
    private BigDecimal rate03;

    @jakarta.persistence.Id
    @Column(name = "RATE04", precision = 10, scale = 4)
    private BigDecimal rate04;

    @jakarta.persistence.Id
    @Column(name = "RATE05", precision = 10, scale = 4)
    private BigDecimal rate05;

    @jakarta.persistence.Id
    @Column(name = "RATE06", precision = 10, scale = 4)
    private BigDecimal rate06;

    @jakarta.persistence.Id
    @Column(name = "RATE07", precision = 10, scale = 4)
    private BigDecimal rate07;

    @jakarta.persistence.Id
    @Column(name = "RATE08", precision = 10, scale = 4)
    private BigDecimal rate08;

    @jakarta.persistence.Id
    @Column(name = "RATE09", precision = 10, scale = 4)
    private BigDecimal rate09;

    @jakarta.persistence.Id
    @Column(name = "RATE10", precision = 10, scale = 4)
    private BigDecimal rate10;

    @jakarta.persistence.Id
    @Column(name = "RATE11", precision = 10, scale = 4)
    private BigDecimal rate11;

    @jakarta.persistence.Id
    @Column(name = "RATE12", precision = 10, scale = 4)
    private BigDecimal rate12;

    @jakarta.persistence.Id
    @Column(name = "RATE13", precision = 10, scale = 4)
    private BigDecimal rate13;

    @jakarta.persistence.Id
    @Column(name = "RATE14", precision = 10, scale = 4)
    private BigDecimal rate14;

    @jakarta.persistence.Id
    @Column(name = "RATE15", precision = 10, scale = 4)
    private BigDecimal rate15;

    @jakarta.persistence.Id
    @Column(name = "RATE16", precision = 10, scale = 4)
    private BigDecimal rate16;

    @jakarta.persistence.Id
    @Column(name = "RATE17", precision = 10, scale = 4)
    private BigDecimal rate17;

    @jakarta.persistence.Id
    @Column(name = "RATE18", precision = 10, scale = 4)
    private BigDecimal rate18;

    @jakarta.persistence.Id
    @Column(name = "RATE19", precision = 10, scale = 4)
    private BigDecimal rate19;

    @jakarta.persistence.Id
    @Column(name = "RATE20", precision = 10, scale = 4)
    private BigDecimal rate20;

    @jakarta.persistence.Id
    @Column(name = "RATE21", precision = 10, scale = 4)
    private BigDecimal rate21;

    @jakarta.persistence.Id
    @Column(name = "RATE22", precision = 10, scale = 4)
    private BigDecimal rate22;

    @jakarta.persistence.Id
    @Column(name = "RATE23", precision = 10, scale = 4)
    private BigDecimal rate23;

    @jakarta.persistence.Id
    @Column(name = "RATE24", precision = 10, scale = 4)
    private BigDecimal rate24;

    @jakarta.persistence.Id
    @Column(name = "RATE25", precision = 10, scale = 4)
    private BigDecimal rate25;

    @jakarta.persistence.Id
    @Column(name = "RATE26", precision = 10, scale = 4)
    private BigDecimal rate26;

    @jakarta.persistence.Id
    @Column(name = "RATE27", precision = 10, scale = 4)
    private BigDecimal rate27;

    @jakarta.persistence.Id
    @Column(name = "RATE28", precision = 10, scale = 4)
    private BigDecimal rate28;

    @jakarta.persistence.Id
    @Column(name = "RATE29", precision = 10, scale = 4)
    private BigDecimal rate29;

    @jakarta.persistence.Id
    @Column(name = "RATE30", precision = 10, scale = 4)
    private BigDecimal rate30;

    @jakarta.persistence.Id
    @Column(name = "RATE31", precision = 10, scale = 4)
    private BigDecimal rate31;

    @jakarta.persistence.Id
    @Column(name = "RATE32", precision = 10, scale = 4)
    private BigDecimal rate32;

    @jakarta.persistence.Id
    @Column(name = "RATE33", precision = 10, scale = 4)
    private BigDecimal rate33;

    @jakarta.persistence.Id
    @Column(name = "RATE34", precision = 10, scale = 4)
    private BigDecimal rate34;

    @jakarta.persistence.Id
    @Column(name = "RATE35", precision = 10, scale = 4)
    private BigDecimal rate35;

    @jakarta.persistence.Id
    @Column(name = "RATE36", precision = 10, scale = 4)
    private BigDecimal rate36;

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

    @Column(name = "ISRCORPCD", length = 20)
    private String isrcorpcd;

    @Column(name = "KAPPLY_YYMM", length = 10)
    private String kapplyYymm;

    @Column(name = "GB_FILTER", length = 20)
    private String gbFilter;

    @Column(name = "적용년월시작", length = 6)
    private String colUnnamed;

    @Column(name = "적용년월종료", length = 6)
    private String colUnnamed2;

    @Column(name = "보종코드", length = 20)
    private String insuranceTypeCode;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String cdDept;
        private String cdPaytype;
        private BigDecimal rate01;
        private BigDecimal rate02;
        private BigDecimal rate03;
        private BigDecimal rate04;
        private BigDecimal rate05;
        private BigDecimal rate06;
        private BigDecimal rate07;
        private BigDecimal rate08;
        private BigDecimal rate09;
        private BigDecimal rate10;
        private BigDecimal rate11;
        private BigDecimal rate12;
        private BigDecimal rate13;
        private BigDecimal rate14;
        private BigDecimal rate15;
        private BigDecimal rate16;
        private BigDecimal rate17;
        private BigDecimal rate18;
        private BigDecimal rate19;
        private BigDecimal rate20;
        private BigDecimal rate21;
        private BigDecimal rate22;
        private BigDecimal rate23;
        private BigDecimal rate24;
        private BigDecimal rate25;
        private BigDecimal rate26;
        private BigDecimal rate27;
        private BigDecimal rate28;
        private BigDecimal rate29;
        private BigDecimal rate30;
        private BigDecimal rate31;
        private BigDecimal rate32;
        private BigDecimal rate33;
        private BigDecimal rate34;
        private BigDecimal rate35;
        private BigDecimal rate36;
        private String noRegist;
        private LocalDateTime dtRegist;
        private String noModify;
        private LocalDateTime dtModify;
    }
}