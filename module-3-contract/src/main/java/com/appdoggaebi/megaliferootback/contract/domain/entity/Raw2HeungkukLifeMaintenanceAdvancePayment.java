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
@Table(name = "RAW2_흥국생명_유지선지급")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HeungkukLifeMaintenanceAdvancePayment.Id.class)
public class Raw2HeungkukLifeMaintenanceAdvancePayment {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "원장_마감월", length = 10)
    private String Closing;

    @jakarta.persistence.Id
    @Column(name = "모집설계사", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "수금설계사", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "모집본부", length = 50)
    private String HeadquartersCode;

    @jakarta.persistence.Id
    @Column(name = "모집점포", length = 50)
    private String Store;

    @jakarta.persistence.Id
    @Column(name = "계약번호", length = 50)
    private String contractNumber;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "성립년월", length = 10)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 10)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "종납년월", length = 10)
    private String colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "당월유지횟수")
    private Long currentMonthMaintenance;

    @jakarta.persistence.Id
    @Column(name = "소멸일자", length = 10)
    private String expiryDate;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 10)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "실효여부", length = 50)
    private String Yn;

    @jakarta.persistence.Id
    @Column(name = "환수횟수")
    private Integer refund;

    @jakarta.persistence.Id
    @Column(name = "월납환산보험료")
    private Long ConvertedPremium;

    @jakarta.persistence.Id
    @Column(name = "초회성적")
    private Long colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "총성적")
    private Long colUnnamed6;

    @jakarta.persistence.Id
    @Column(name = "총선지급")
    private Long AdvancePayment;

    @jakarta.persistence.Id
    @Column(name = "초회지급")
    private Long Payment;

    @jakarta.persistence.Id
    @Column(name = "총환수")
    private Long totalRefund;

    @jakarta.persistence.Id
    @Column(name = "당월환수")
    private Long currentMonthRefund;

    @jakarta.persistence.Id
    @Column(name = "당월지급")
    private Long currentMonthPayment;

    @jakarta.persistence.Id
    @Column(name = "상품구분", length = 50)
    private String productType;

    @jakarta.persistence.Id
    @Column(name = "지사코드", length = 50)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "실행일", length = 10)
    private String colUnnamed7;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 50)
    private String insuranceType;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String Closing;
        private String colUnnamed;
        private String colUnnamed2;
        private String HeadquartersCode;
        private String Store;
        private String contractNumber;
        private String contractDate;
        private String colUnnamed3;
        private String paymentCycle;
        private String contractStatus;
        private String colUnnamed4;
        private Long currentMonthMaintenance;
        private String expiryDate;
        private String productCode;
        private String Yn;
        private Integer refund;
        private Long ConvertedPremium;
        private Long colUnnamed5;
        private Long colUnnamed6;
        private Long AdvancePayment;
        private Long Payment;
        private Long totalRefund;
        private Long currentMonthRefund;
        private Long currentMonthPayment;
        private String productType;
        private String branchCode;
        private String colUnnamed7;
        private String insuranceType;
    }
}