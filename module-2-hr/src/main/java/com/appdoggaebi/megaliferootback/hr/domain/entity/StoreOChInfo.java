package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "점포_임차정보")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(StoreOChInfo.Id.class)
public class StoreOChInfo {

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "임차개시일", length = 8)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "임차종료일", length = 8)
    private String colUnnamed2;

    @Column(name = "임차여부", length = 1)
    private String Yn;

    @Column(name = "임차상태", length = 10)
    private String Status;

    @Column(name = "임차면적", precision = 18, scale = 8)
    private BigDecimal colUnnamed3;

    @Column(name = "전용면적", precision = 18, scale = 8)
    private BigDecimal colUnnamed4;

    @Column(name = "임차형태", length = 10)
    private String colUnnamed5;

    @Column(name = "보증금")
    private Long guarantee;

    @Column(name = "월임차료")
    private Long colUnnamed6;

    @Column(name = "월관리비")
    private Long Management;

    @Column(name = "집기")
    private Long colUnnamed7;

    @Column(name = "인테리어")
    private Long colUnnamed8;

    @Column(name = "환산월임차료")
    private Long conversion;

    @Column(name = "목표계")
    private Long target;

    @Column(name = "평당환산임차료")
    private Long conversionAlt;

    @Column(name = "건물명", length = 50)
    private String Name;

    @Column(name = "임대인", length = 50)
    private String colUnnamed9;

    @Column(name = "비고", length = 200)
    private String remarks;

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
        private String storeCode;
        private String insuranceCompanyCode;
        private String colUnnamed;
        private Long serialNumber;
    }
}