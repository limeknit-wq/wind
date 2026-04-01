package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "점포_경과차별리쿠르팅비율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(StoreGGChByRKRTBRate.Id.class)
public class StoreGGChByRKRTBRate {

    @jakarta.persistence.Id
    @Column(name = "점포등급코드", length = 10)
    private String storeGradeCode;

    @jakarta.persistence.Id
    @Column(name = "경과차년도코드", length = 10)
    private String YearCode;

    @jakarta.persistence.Id
    @Column(name = "시작년월", length = 6)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "종료년월", length = 6)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "리쿠르팅비율", precision = 10, scale = 6)
    private BigDecimal Rate;

    @Column(name = "캠페인비율", precision = 10, scale = 6)
    private BigDecimal Rate2;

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
        private String storeGradeCode;
        private String YearCode;
        private String colUnnamed;
        private String colUnnamed2;
        private Long serialNumber;
    }
}