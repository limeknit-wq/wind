package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "원수사별소득정산항목_계산식_이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(OSSBySDSettlementItemGSSHistory.Id.class)
public class OSSBySDSettlementItemGSSHistory {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "항목구분코드", length = 3)
    private String itemCategoryCode;

    @jakarta.persistence.Id
    @Column(name = "항목코드", length = 6)
    private String itemCode;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 2)
    private String category;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "처리구분", length = 20)
    private String processingCategory;

    @Column(name = "적용지급율01", length = 10)
    private String PaymentRate01;

    @Column(name = "적용지급율02", length = 10)
    private String PaymentRate02;

    @Column(name = "적용지급율03", length = 10)
    private String PaymentRate03;

    @Column(name = "적용지급율04", length = 10)
    private String PaymentRate04;

    @Column(name = "칼럼01", length = 100)
    private String col01;

    @Column(name = "칼럼부호", length = 1)
    private String colUnnamed;

    @Column(name = "테이블명", length = 100)
    private String tableName;

    @Column(name = "조건01", length = 500)
    private String col012;

    @Column(name = "조건02", length = 500)
    private String col02;

    @Column(name = "계산식", length = 200)
    private String colUnnamed2;

    @Column(name = "SP명", length = 200)
    private String sPName;

    @Column(name = "비고", columnDefinition = "nvarchar(max)")
    private String remarks;

    @Column(name = "등록자", length = 10)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정자", length = 10)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String insuranceCompanyCode;
        private String itemCategoryCode;
        private String itemCode;
        private String category;
        private Long serialNumber;
    }
}