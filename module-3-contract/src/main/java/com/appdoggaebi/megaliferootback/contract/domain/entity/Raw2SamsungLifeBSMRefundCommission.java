package com.appdoggaebi.megaliferootback.contract.domain.entity;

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
@Table(name = "RAW2_삼성생명_발생및환수수수료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2SamsungLifeBSMRefundCommission.Id.class)
public class Raw2SamsungLifeBSMRefundCommission {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @jakarta.persistence.Id
    @Column(name = "수금점포명", length = 50)
    private String StoreName;

    @jakarta.persistence.Id
    @Column(name = "수금점포코드", length = 50)
    private String StoreCode;

    @jakarta.persistence.Id
    @Column(name = "수금대표코드", length = 50)
    private String RepresentativeCode;

    @jakarta.persistence.Id
    @Column(name = "적용대표코드", length = 50)
    private String RepresentativeCode2;

    @jakarta.persistence.Id
    @Column(name = "모집점포명", length = 50)
    private String StoreName2;

    @jakarta.persistence.Id
    @Column(name = "모집점포코드", length = 50)
    private String StoreCode2;

    @jakarta.persistence.Id
    @Column(name = "모집대표코드", length = 50)
    private String RepresentativeCode3;

    @jakarta.persistence.Id
    @Column(name = "계약번호", length = 50)
    private String contractNumber;

    @jakarta.persistence.Id
    @Column(name = "모집설계사", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "수금설계사", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "월납월초")
    private Long colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "환산TP")
    private Long conversionTP;

    @jakarta.persistence.Id
    @Column(name = "선지급")
    private Long advancePayment;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 10)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "상품분류", length = 50)
    private String productClassification;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 200)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 50)
    private String insuranceType;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "수수료분류", length = 50)
    private String commissionCategory;

    @jakarta.persistence.Id
    @Column(name = "전략상품코드", length = 50)
    private String strategicProductCode;

    @jakarta.persistence.Id
    @Column(name = "파라미터1", length = 50)
    private String col1;

    @jakarta.persistence.Id
    @Column(name = "파라미터2", length = 50)
    private String col2;

    @jakarta.persistence.Id
    @Column(name = "납입기간")
    private Integer colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "파트너C지급률", precision = 18, scale = 3)
    private BigDecimal CPayment;

    @jakarta.persistence.Id
    @Column(name = "고능률B지급률", precision = 18, scale = 3)
    private BigDecimal BPayment;

    @jakarta.persistence.Id
    @Column(name = "계약관리C")
    private Long contractManagementC;

    @jakarta.persistence.Id
    @Column(name = "파트너C")
    private Long C;

    @jakarta.persistence.Id
    @Column(name = "고능률B")
    private Long B;

    @jakarta.persistence.Id
    @Column(name = "기본C")
    private Long C2;

    @jakarta.persistence.Id
    @Column(name = "수금C")
    private Long C3;

    @jakarta.persistence.Id
    @Column(name = "수수료계")
    private Long commission;

    @jakarta.persistence.Id
    @Column(name = "기환수분")
    private Long Refund;

    @jakarta.persistence.Id
    @Column(name = "파트너C환수율", precision = 18, scale = 3)
    private BigDecimal CRefundRate;

    @jakarta.persistence.Id
    @Column(name = "고능률B환수율", precision = 18, scale = 3)
    private BigDecimal BRefundRate;

    @jakarta.persistence.Id
    @Column(name = "계약상태_상세", length = 20)
    private String contractStatus_Detail;

    @jakarta.persistence.Id
    @Column(name = "임시1", length = 50)
    private String temp1;

    @jakarta.persistence.Id
    @Column(name = "임시2", length = 50)
    private String temp2;

    @jakarta.persistence.Id
    @Column(name = "임시3", length = 50)
    private String temp3;

    @jakarta.persistence.Id
    @Column(name = "임시4", length = 50)
    private String temp4;

    @jakarta.persistence.Id
    @Column(name = "임시5", length = 50)
    private String temp5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
        private String StoreName;
        private String StoreCode;
        private String RepresentativeCode;
        private String RepresentativeCode2;
        private String StoreName2;
        private String StoreCode2;
        private String RepresentativeCode3;
        private String contractNumber;
        private String colUnnamed;
        private String colUnnamed2;
        private Long totalPremium;
        private Long colUnnamed3;
        private Long conversionTP;
        private Long advancePayment;
        private String paymentCycle;
        private String productClassification;
        private String productName;
        private String insuranceType;
        private String contractorName;
        private String commissionCategory;
        private String strategicProductCode;
        private String col1;
        private String col2;
        private Integer colUnnamed4;
        private String contractDate;
        private Integer paymentInstallment;
        private BigDecimal CPayment;
        private BigDecimal BPayment;
        private Long contractManagementC;
        private Long C;
        private Long B;
        private Long C2;
        private Long C3;
        private Long commission;
        private Long Refund;
        private BigDecimal CRefundRate;
        private BigDecimal BRefundRate;
        private String contractStatus_Detail;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}