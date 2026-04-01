package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_점포KPI")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyStoreKPI.Id.class)
public class SyStoreKPI {

    @jakarta.persistence.Id
    @Column(name = "목표년도", length = 4)
    private String targetYear;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "점포구분", length = 2)
    private String storeType;

    @Column(name = "재적_6월말")
    private Integer col6;

    @Column(name = "재적_12월말")
    private Integer col12;

    @Column(name = "생보가동률", precision = 5, scale = 1)
    private BigDecimal colUnnamed;

    @Column(name = "생보인당MIP")
    private Long MIP;

    @Column(name = "생보인당MC")
    private Long MC;

    @Column(name = "생보인당건수", precision = 5, scale = 1)
    private BigDecimal Count;

    @Column(name = "응당_213회", precision = 5, scale = 1)
    private BigDecimal col213;

    @Column(name = "확정_13회", precision = 5, scale = 1)
    private BigDecimal col13;

    @Column(name = "확정_25회", precision = 5, scale = 1)
    private BigDecimal col25;

    @Column(name = "재적_1월")
    private Integer col1;

    @Column(name = "재적_2월")
    private Integer col2;

    @Column(name = "재적_3월")
    private Integer col3;

    @Column(name = "재적_4월")
    private Integer col4;

    @Column(name = "재적_5월")
    private Integer col5;

    @Column(name = "재적_6월")
    private Integer col62;

    @Column(name = "재적_7월")
    private Integer col7;

    @Column(name = "재적_8월")
    private Integer col8;

    @Column(name = "재적_9월")
    private Integer col9;

    @Column(name = "재적_10월")
    private Integer col10;

    @Column(name = "재적_11월")
    private Integer col11;

    @Column(name = "재적_12월")
    private Integer col122;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String targetYear;
        private String storeCode;
    }
}