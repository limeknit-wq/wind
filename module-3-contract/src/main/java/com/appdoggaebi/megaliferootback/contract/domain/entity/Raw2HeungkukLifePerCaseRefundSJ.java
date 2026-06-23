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
@Table(name = "RAW2_흥국생명_건별환수성적")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HeungkukLifePerCaseRefundSJ.Id.class)
public class Raw2HeungkukLifePerCaseRefundSJ {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "마감년월", length = 10)
    private String closingMonth;

    @jakarta.persistence.Id
    @Column(name = "계약번호", length = 50)
    private String contractNumber;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 200)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "모집설계사", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "수금점포", length = 50)
    private String Store;

    @jakarta.persistence.Id
    @Column(name = "수금설계사", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 10)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "종납년월", length = 10)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "당월유지회수")
    private Integer currentMonthMaintenance;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "환수성적")
    private Long refund;

    @jakarta.persistence.Id
    @Column(name = "계약일", length = 10)
    private String contract;

    @jakarta.persistence.Id
    @Column(name = "소멸일", length = 10)
    private String colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "환산성적")
    private Long conversion;

    @jakarta.persistence.Id
    @Column(name = "환수율", length = 10)
    private String refundRate;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "납입기간", length = 10)
    private String colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "지사코드", length = 10)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "상품성향3대", length = 50)
    private String product3;

    @jakarta.persistence.Id
    @Column(name = "실행일", length = 10)
    private String colUnnamed6;

    @jakarta.persistence.Id
    @Column(name = "변액상품여부", length = 10)
    private String ProductYn;

    @jakarta.persistence.Id
    @Column(name = "할인율", length = 10)
    private String Rate;

    @jakarta.persistence.Id
    @Column(name = "이전여부16년", length = 10)
    private String Yn16;

    @jakarta.persistence.Id
    @Column(name = "음수환수율", length = 10)
    private String refundRateAlt;

    @jakarta.persistence.Id
    @Column(name = "성과환수율", length = 10)
    private String performanceRefundRate;

    @jakarta.persistence.Id
    @Column(name = "운영지원환수율", length = 10)
    private String RefundRate2;

    @jakarta.persistence.Id
    @Column(name = "보장성판매환수율", length = 10)
    private String SalesRefundRate;

    @jakarta.persistence.Id
    @Column(name = "초기지원환수율", length = 10)
    private String RefundRate3;

    @jakarta.persistence.Id
    @Column(name = "음수환수금액")
    private Long RefundAmount;

    @jakarta.persistence.Id
    @Column(name = "성과환수금액")
    private Long performanceRefundAmount;

    @jakarta.persistence.Id
    @Column(name = "운영지원환수금액")
    private Long RefundAmount2;

    @jakarta.persistence.Id
    @Column(name = "보장성판매환수금액")
    private Long SalesRefundAmount;

    @jakarta.persistence.Id
    @Column(name = "초기지원환수")
    private Long refundAlt;

    @jakarta.persistence.Id
    @Column(name = "모집성과환수율", length = 10)
    private String recruitPerformanceRefundRate;

    @jakarta.persistence.Id
    @Column(name = "모집성과환수금액")
    private Long recruitPerformanceRefundAmount;

    @jakarta.persistence.Id
    @Column(name = "변액판매환수율", length = 10)
    private String SalesRefundRate2;

    @jakarta.persistence.Id
    @Column(name = "변액판매환수금액")
    private Long SalesRefundAmount2;

    @jakarta.persistence.Id
    @Column(name = "운영지원환수금액1")
    private Long RefundAmount1;

    @jakarta.persistence.Id
    @Column(name = "이전여부18년4월", length = 10)
    private String Yn184;

    @jakarta.persistence.Id
    @Column(name = "신계약성과환수금액")
    private Long ContractPerformanceRefundAmount;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 50)
    private String insuranceType;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String closingMonth;
        private String contractNumber;
        private String productName;
        private String colUnnamed;
        private String Store;
        private String colUnnamed2;
        private String productCode;
        private Long totalPremium;
        private String paymentCycle;
        private String colUnnamed3;
        private Integer currentMonthMaintenance;
        private String contractStatus;
        private Long refund;
        private String contract;
        private String colUnnamed4;
        private Long conversion;
        private String refundRate;
        private String contractorName;
        private String colUnnamed5;
        private String branchCode;
        private String product3;
        private String colUnnamed6;
        private String ProductYn;
        private String Rate;
        private String Yn16;
        private String refundRateAlt;
        private String performanceRefundRate;
        private String RefundRate2;
        private String SalesRefundRate;
        private String RefundRate3;
        private Long RefundAmount;
        private Long performanceRefundAmount;
        private Long RefundAmount2;
        private Long SalesRefundAmount;
        private Long refundAlt;
        private String recruitPerformanceRefundRate;
        private Long recruitPerformanceRefundAmount;
        private String SalesRefundRate2;
        private Long SalesRefundAmount2;
        private Long RefundAmount1;
        private String Yn184;
        private Long ContractPerformanceRefundAmount;
        private String insuranceType;
    }
}