package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "상품코드_이관용")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ProductCodeOGO.Id.class)
public class ProductCodeOGO {

    @jakarta.persistence.Id
    @Column(name = "제휴사코드", length = 50)
    private String partnerCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 20)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @Column(name = "상품구분", length = 100)
    private String productType;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "대표상품명", length = 100)
    private String representativeProductName;

    @Column(name = "상품대분류", length = 100)
    private String productMajorCategory;

    @Column(name = "상품중분류", length = 100)
    private String productMiddleCategory;

    @Column(name = "상품소분류", length = 100)
    private String productMinorCategory;

    @Column(name = "상품액")
    private Integer productAmount;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "판매시작일자", length = 10)
    private String saleStartDate;

    @Column(name = "판매종료일자", length = 10)
    private String saleEndDate;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "수정자", length = 15)
    private String modifier;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Column(name = "보종코드", length = 10)
    private String insuranceTypeCode;

    @Column(name = "보종명", length = 30)
    private String insuranceTypeName;

    @Column(name = "보종상세", length = 10)
    private String insuranceTypeDetail;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String partnerCompanyCode;
        private String productCode;
        private Integer serialNumber;
    }
}