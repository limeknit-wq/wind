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
@Table(name = "RAW2_DGB생명_신계약_NEW")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2DgbLifeSContractNEW.Id.class)
public class Raw2DgbLifeSContractNEW {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "계약번호", length = 50)
    private String contractNumber;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 50)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "업적월", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "지급환수구분", length = 50)
    private String paymentRefundType;

    @jakarta.persistence.Id
    @Column(name = "수수료코드", length = 50)
    private String commissionCode;

    @jakarta.persistence.Id
    @Column(name = "수수료명", length = 50)
    private String commissionName;

    @jakarta.persistence.Id
    @Column(name = "보종코드", length = 50)
    private String insuranceTypeCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 50)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "상품군", length = 50)
    private String productGroup;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 50)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "입금일자", length = 50)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "소멸일자", length = 50)
    private String expiryDate;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "계약상태명", length = 50)
    private String contractStatusName;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 50)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "납입주기명", length = 50)
    private String paymentCycleName;

    @jakarta.persistence.Id
    @Column(name = "납기", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "보기", length = 50)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "계약고", length = 50)
    private String contract;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "지급설계사", length = 50)
    private String payment;

    @jakarta.persistence.Id
    @Column(name = "지급설계사명", length = 50)
    private String paymentName;

    @jakarta.persistence.Id
    @Column(name = "지급설계사지역단", length = 50)
    private String payment2;

    @jakarta.persistence.Id
    @Column(name = "지급지역단명", length = 50)
    private String paymentName2;

    @jakarta.persistence.Id
    @Column(name = "지금설계사지점", length = 50)
    private String SubBranchCode;

    @jakarta.persistence.Id
    @Column(name = "지급지점명", length = 50)
    private String paymentSubBranchName;

    @jakarta.persistence.Id
    @Column(name = "수금채널", length = 50)
    private String Channel;

    @jakarta.persistence.Id
    @Column(name = "수금지역단", length = 50)
    private String colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "수금지역단명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "수금지점", length = 50)
    private String SubBranchCode2;

    @jakarta.persistence.Id
    @Column(name = "수금지점명", length = 50)
    private String SubBranchName;

    @jakarta.persistence.Id
    @Column(name = "수금설계사", length = 50)
    private String colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "수금설계사명", length = 50)
    private String Name2;

    @jakarta.persistence.Id
    @Column(name = "수금설계사위촉일", length = 50)
    private String Commission2;

    @jakarta.persistence.Id
    @Column(name = "수금설계사재위촉일", length = 50)
    private String Commission22;

    @jakarta.persistence.Id
    @Column(name = "수금설계사해촉일", length = 50)
    private String colUnnamed6;

    @jakarta.persistence.Id
    @Column(name = "수금설계사직책코드", length = 50)
    private String PositionCode;

    @jakarta.persistence.Id
    @Column(name = "수금설계사내근여부", length = 50)
    private String Yn;

    @jakarta.persistence.Id
    @Column(name = "모집채널", length = 50)
    private String Channel2;

    @jakarta.persistence.Id
    @Column(name = "모집지역단", length = 50)
    private String colUnnamed7;

    @jakarta.persistence.Id
    @Column(name = "모집지역단명", length = 50)
    private String Name3;

    @jakarta.persistence.Id
    @Column(name = "모집지점", length = 50)
    private String SubBranchCode3;

    @jakarta.persistence.Id
    @Column(name = "모집지점명", length = 50)
    private String SubBranchName2;

    @jakarta.persistence.Id
    @Column(name = "모집설계사", length = 50)
    private String colUnnamed8;

    @jakarta.persistence.Id
    @Column(name = "모집설계사명", length = 50)
    private String Name4;

    @jakarta.persistence.Id
    @Column(name = "모집설계사위촉일", length = 50)
    private String Commission23;

    @jakarta.persistence.Id
    @Column(name = "모집설계사재위촉일", length = 50)
    private String Commission24;

    @jakarta.persistence.Id
    @Column(name = "모집설계사해촉일", length = 50)
    private String colUnnamed9;

    @jakarta.persistence.Id
    @Column(name = "모집설계사직책코드", length = 50)
    private String PositionCode2;

    @jakarta.persistence.Id
    @Column(name = "모집설계사내근여부", length = 50)
    private String Yn2;

    @jakarta.persistence.Id
    @Column(name = "최초환산성적")
    private Long Conversion;

    @jakarta.persistence.Id
    @Column(name = "유지성적")
    private Long maintenance;

    @jakarta.persistence.Id
    @Column(name = "수수료")
    private Long commission;

    @jakarta.persistence.Id
    @Column(name = "지급여부", length = 50)
    private String paymentYn;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Long paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "입금상태", length = 50)
    private String Status;

    @jakarta.persistence.Id
    @Column(name = "지급률", precision = 18, scale = 3)
    private BigDecimal payment3;

    @jakarta.persistence.Id
    @Column(name = "최종납입년월", length = 50)
    private String colUnnamed10;

    @jakarta.persistence.Id
    @Column(name = "계약자연령", length = 50)
    private String contractor;

    @jakarta.persistence.Id
    @Column(name = "피보험자명", length = 50)
    private String insuredName;

    @jakarta.persistence.Id
    @Column(name = "피보험자연령", length = 50)
    private String insured;

    @jakarta.persistence.Id
    @Column(name = "수금방법", length = 50)
    private String collectionMethod;

    @jakarta.persistence.Id
    @Column(name = "선납도래여부", length = 50)
    private String Yn3;

    @jakarta.persistence.Id
    @Column(name = "상품보종", length = 100)
    private String productInsuranceType;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String contractNumber;
        private String storeCode;
        private String colUnnamed;
        private String paymentRefundType;
        private String commissionCode;
        private String commissionName;
        private String insuranceTypeCode;
        private String productName;
        private String productGroup;
        private String contractDate;
        private String DateValue;
        private String expiryDate;
        private String contractStatus;
        private String contractStatusName;
        private String paymentCycle;
        private String paymentCycleName;
        private String colUnnamed2;
        private String colUnnamed3;
        private String contract;
        private Long totalPremium;
        private String payment;
        private String paymentName;
        private String payment2;
        private String paymentName2;
        private String SubBranchCode;
        private String paymentSubBranchName;
        private String Channel;
        private String colUnnamed4;
        private String Name;
        private String SubBranchCode2;
        private String SubBranchName;
        private String colUnnamed5;
        private String Name2;
        private String Commission2;
        private String Commission22;
        private String colUnnamed6;
        private String PositionCode;
        private String Yn;
        private String Channel2;
        private String colUnnamed7;
        private String Name3;
        private String SubBranchCode3;
        private String SubBranchName2;
        private String colUnnamed8;
        private String Name4;
        private String Commission23;
        private String Commission24;
        private String colUnnamed9;
        private String PositionCode2;
        private String Yn2;
        private Long Conversion;
        private Long maintenance;
        private Long commission;
        private String paymentYn;
        private Long paymentInstallment;
        private String Status;
        private BigDecimal payment3;
        private String colUnnamed10;
        private String contractor;
        private String insuredName;
        private String insured;
        private String collectionMethod;
        private String Yn3;
        private String productInsuranceType;
    }
}