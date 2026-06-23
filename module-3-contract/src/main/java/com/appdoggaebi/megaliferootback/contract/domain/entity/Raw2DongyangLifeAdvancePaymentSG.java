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

@Entity
@Table(name = "RAW2_동양생명_선지급수금")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2DongyangLifeAdvancePaymentSG.Id.class)
public class Raw2DongyangLifeAdvancePaymentSG {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집사번", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "수금사번", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 200)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "상품구분", length = 50)
    private String productType;

    @jakarta.persistence.Id
    @Column(name = "납방", length = 50)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "실수방", length = 50)
    private String colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "보험료", length = 50)
    private String premium;

    @jakarta.persistence.Id
    @Column(name = "월납기준", length = 50)
    private String Standard;

    @jakarta.persistence.Id
    @Column(name = "환산")
    private Long conversion;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 50)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "최종회차", length = 50)
    private String Installment;

    @jakarta.persistence.Id
    @Column(name = "초회실수", length = 50)
    private String colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "선지급수당")
    private Long advancePayment;

    @jakarta.persistence.Id
    @Column(name = "사업단", length = 50)
    private String businessUnitCode;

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
        private String policyNumber;
        private String colUnnamed;
        private String colUnnamed2;
        private String productCode;
        private String productName;
        private String productType;
        private String colUnnamed3;
        private String colUnnamed4;
        private String premium;
        private String Standard;
        private Long conversion;
        private String contractDate;
        private String Installment;
        private String colUnnamed5;
        private Long advancePayment;
        private String businessUnitCode;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}