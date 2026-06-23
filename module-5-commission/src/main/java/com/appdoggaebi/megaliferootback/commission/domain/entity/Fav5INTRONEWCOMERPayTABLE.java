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

@Entity
@Table(name = "FAV5_INTRO_NEWCOMER_PAY_TABLE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav5INTRONEWCOMERPayTABLE.Id.class)
public class Fav5INTRONEWCOMERPayTABLE {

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

    @Column(name = "NM_PAYTYPE", length = 100)
    private String nmPaytype;

    @Column(name = "NO_REGIST", columnDefinition = "nchar(10)")
    private String noRegist;

    @Column(name = "DT_REGIST", columnDefinition = "nchar(10)")
    private String dtRegist;

    @Column(name = "NO_MODIFY", columnDefinition = "nchar(10)")
    private String noModify;

    @Column(name = "DT_MODIFY", columnDefinition = "nchar(10)")
    private String dtModify;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String cdDept;
        private String cdPaytype;
    }
}