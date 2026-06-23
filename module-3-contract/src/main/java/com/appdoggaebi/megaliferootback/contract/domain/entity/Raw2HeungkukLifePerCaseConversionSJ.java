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
@Table(name = "RAW2_흥국생명_건별환산성적")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HeungkukLifePerCaseConversionSJ.Id.class)
public class Raw2HeungkukLifePerCaseConversionSJ {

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
    @Column(name = "모집점포", length = 50)
    private String Store;

    @jakarta.persistence.Id
    @Column(name = "수금설계사", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "수금점포", length = 50)
    private String Store2;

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
    @Column(name = "환산성적")
    private Long conversion;

    @jakarta.persistence.Id
    @Column(name = "당월환산성적")
    private Long currentMonthConversion;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 100)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "납입기간", length = 10)
    private String colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "지사코드", length = 10)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "상품성향3대", length = 50)
    private String product3;

    @jakarta.persistence.Id
    @Column(name = "실행일", length = 10)
    private String colUnnamed5;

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
    @Column(name = "부활여부", length = 10)
    private String Yn;

    @jakarta.persistence.Id
    @Column(name = "모집지급률", length = 10)
    private String Payment;

    @jakarta.persistence.Id
    @Column(name = "성과지급률", length = 10)
    private String performancePayment;

    @jakarta.persistence.Id
    @Column(name = "보장성지급률", length = 10)
    private String Payment2;

    @jakarta.persistence.Id
    @Column(name = "초기지원지급률", length = 10)
    private String Payment3;

    @jakarta.persistence.Id
    @Column(name = "운영지원지급률", length = 10)
    private String Payment4;

    @jakarta.persistence.Id
    @Column(name = "변액판매지급률", length = 10)
    private String SalesPayment;

    @jakarta.persistence.Id
    @Column(name = "고능률지급률", length = 10)
    private String Payment5;

    @jakarta.persistence.Id
    @Column(name = "모집수수료")
    private Long Commission;

    @jakarta.persistence.Id
    @Column(name = "성과수수료")
    private Long performanceCommission;

    @jakarta.persistence.Id
    @Column(name = "보장성판매금액")
    private Long SalesAmount;

    @jakarta.persistence.Id
    @Column(name = "초기지원금액")
    private Long Amount;

    @jakarta.persistence.Id
    @Column(name = "운영지원금액")
    private Long Amount2;

    @jakarta.persistence.Id
    @Column(name = "변액지원금액")
    private Long Amount3;

    @jakarta.persistence.Id
    @Column(name = "고능률지원금액")
    private Long Amount4;

    @jakarta.persistence.Id
    @Column(name = "모집성과지급률", length = 10)
    private String recruitPerformancePayment;

    @jakarta.persistence.Id
    @Column(name = "모집성과금액")
    private Long PerformanceAmount;

    @jakarta.persistence.Id
    @Column(name = "변액판매금액")
    private Long SalesAmount2;

    @jakarta.persistence.Id
    @Column(name = "운영지원금액1")
    private Long Amount1;

    @jakarta.persistence.Id
    @Column(name = "신계약성과지급률", length = 10)
    private String ContractPerformancePayment;

    @jakarta.persistence.Id
    @Column(name = "신계약성과금액")
    private Long ContractPerformanceAmount;

    @jakarta.persistence.Id
    @Column(name = "운영지원지급률2", length = 10)
    private String Payment22;

    @jakarta.persistence.Id
    @Column(name = "운영지원금액2")
    private Long Amount22;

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
        private String Store2;
        private String productCode;
        private Long totalPremium;
        private String paymentCycle;
        private String colUnnamed3;
        private Integer currentMonthMaintenance;
        private String contractStatus;
        private Long conversion;
        private Long currentMonthConversion;
        private String contractDate;
        private String contractorName;
        private String colUnnamed4;
        private String branchCode;
        private String product3;
        private String colUnnamed5;
        private String ProductYn;
        private String Rate;
        private String Yn16;
        private String Yn;
        private String Payment;
        private String performancePayment;
        private String Payment2;
        private String Payment3;
        private String Payment4;
        private String SalesPayment;
        private String Payment5;
        private Long Commission;
        private Long performanceCommission;
        private Long SalesAmount;
        private Long Amount;
        private Long Amount2;
        private Long Amount3;
        private Long Amount4;
        private String recruitPerformancePayment;
        private Long PerformanceAmount;
        private Long SalesAmount2;
        private Long Amount1;
        private String ContractPerformancePayment;
        private Long ContractPerformanceAmount;
        private String Payment22;
        private Long Amount22;
        private String insuranceType;
    }
}