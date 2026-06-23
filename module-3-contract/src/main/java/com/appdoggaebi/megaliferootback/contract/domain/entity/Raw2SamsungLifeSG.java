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
@Table(name = "RAW2_삼성생명_신규")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2SamsungLifeSG.Id.class)
public class Raw2SamsungLifeSG {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "모집점포", length = 50)
    private String Store;

    @jakarta.persistence.Id
    @Column(name = "모집점포코드", length = 50)
    private String StoreCode;

    @jakarta.persistence.Id
    @Column(name = "모집대표코드", length = 50)
    private String RepresentativeCode;

    @jakarta.persistence.Id
    @Column(name = "수금점포", length = 50)
    private String Store2;

    @jakarta.persistence.Id
    @Column(name = "수금점포코드", length = 50)
    private String StoreCode2;

    @jakarta.persistence.Id
    @Column(name = "수금대표코드", length = 50)
    private String RepresentativeCode2;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 50)
    private String category;

    @jakarta.persistence.Id
    @Column(name = "계약번호", length = 50)
    private String contractNumber;

    @jakarta.persistence.Id
    @Column(name = "수금설계사", length = 20)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "모집설계사", length = 20)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "월납월초")
    private Long colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "환산TP")
    private Long conversionTP;

    @jakarta.persistence.Id
    @Column(name = "신계약커미션")
    private Long Contract;

    @jakarta.persistence.Id
    @Column(name = "납입횟수")
    private Integer colUnnamed4;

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
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "납입방법", length = 50)
    private String paymentMethod;

    @jakarta.persistence.Id
    @Column(name = "청약일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "납입일자", length = 10)
    private String paymentDate;

    @jakarta.persistence.Id
    @Column(name = "응당년월", length = 10)
    private String colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 50)
    private String insuranceType;

    @jakarta.persistence.Id
    @Column(name = "전략커미션")
    private Long colUnnamed6;

    @jakarta.persistence.Id
    @Column(name = "파트너커미션")
    private Long colUnnamed7;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String Store;
        private String StoreCode;
        private String RepresentativeCode;
        private String Store2;
        private String StoreCode2;
        private String RepresentativeCode2;
        private String category;
        private String contractNumber;
        private String colUnnamed;
        private String colUnnamed2;
        private Long colUnnamed3;
        private Long conversionTP;
        private Long Contract;
        private Integer colUnnamed4;
        private String paymentCycle;
        private String productClassification;
        private String productName;
        private String contractorName;
        private Long totalPremium;
        private String paymentMethod;
        private String DateValue;
        private String paymentDate;
        private String colUnnamed5;
        private String contractDate;
        private String insuranceType;
        private Long colUnnamed6;
        private Long colUnnamed7;
    }
}