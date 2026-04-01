package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "점포_규정관리_IMSI")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(StoreRuleManagementIMSI.Id.class)
public class StoreRuleManagementIMSI {

    @jakarta.persistence.Id
    @Column(name = "점포구분", length = 5)
    private String storeType;

    @jakarta.persistence.Id
    @Column(name = "등급", length = 10)
    private String grade;

    @jakarta.persistence.Id
    @Column(name = "시작년월", length = 6)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "종료년월", length = 6)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "기본경비")
    private Long colUnnamed3;

    @Column(name = "비례경비", precision = 18, scale = 4)
    private BigDecimal colUnnamed4;

    @Column(name = "위험충당금1", precision = 18, scale = 4)
    private BigDecimal col1;

    @Column(name = "리쿠르팅1", precision = 18, scale = 4)
    private BigDecimal col12;

    @Column(name = "위험충당금2", precision = 18, scale = 4)
    private BigDecimal col2;

    @Column(name = "리쿠르팅2", precision = 18, scale = 4)
    private BigDecimal col22;

    @Column(name = "익월지급율", precision = 18, scale = 4)
    private BigDecimal PaymentRate;

    @Column(name = "최종지급율", precision = 18, scale = 4)
    private BigDecimal PaymentRate2;

    @Column(name = "최종공제비율", precision = 18, scale = 4)
    private BigDecimal DeductionRate;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "정렬순서")
    private Integer SortOrder;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String storeType;
        private String grade;
        private String colUnnamed;
        private String colUnnamed2;
        private String registerEmployeeCode;
        private String modifyEmployeeCode;
    }
}