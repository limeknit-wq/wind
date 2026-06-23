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
@Table(name = "RAW2_DGB생명_환수_NEW")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2DgbLifeRefundNEW.Id.class)
public class Raw2DgbLifeRefundNEW {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 100)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 100)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "마감년월", length = 100)
    private String closingMonth;

    @jakarta.persistence.Id
    @Column(name = "보종코드", length = 100)
    private String insuranceTypeCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "상품군", length = 100)
    private String productGroup;

    @jakarta.persistence.Id
    @Column(name = "계약상태코드", length = 100)
    private String contractStatusCode;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 100)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 100)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "납입주기명", length = 100)
    private String paymentCycleName;

    @jakarta.persistence.Id
    @Column(name = "납기", length = 100)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "보기", length = 100)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "계약고")
    private Long contract;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 100)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "소멸일자", length = 100)
    private String expiryDate;

    @jakarta.persistence.Id
    @Column(name = "최종납입년월", length = 100)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "최종납입회수")
    private Long colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "실제납입회수")
    private Long colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "최초환산성적")
    private Long Conversion;

    @jakarta.persistence.Id
    @Column(name = "회차차감")
    private Long installment;

    @jakarta.persistence.Id
    @Column(name = "유지환산")
    private Long maintenanceConversion;

    @jakarta.persistence.Id
    @Column(name = "환수환산성적")
    private Long refundConversion;

    @jakarta.persistence.Id
    @Column(name = "모집채널", length = 100)
    private String Channel;

    @jakarta.persistence.Id
    @Column(name = "모집지역단", length = 100)
    private String colUnnamed6;

    @jakarta.persistence.Id
    @Column(name = "모집지역단명", length = 100)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "모집지점", length = 100)
    private String SubBranchCode;

    @jakarta.persistence.Id
    @Column(name = "모집지점명", length = 100)
    private String SubBranchName;

    @jakarta.persistence.Id
    @Column(name = "모집팀", length = 100)
    private String Team;

    @jakarta.persistence.Id
    @Column(name = "모집반", length = 100)
    private String colUnnamed7;

    @jakarta.persistence.Id
    @Column(name = "모집설계사", length = 100)
    private String colUnnamed8;

    @jakarta.persistence.Id
    @Column(name = "모집설계사명", length = 100)
    private String Name2;

    @jakarta.persistence.Id
    @Column(name = "위촉일", length = 100)
    private String commission2;

    @jakarta.persistence.Id
    @Column(name = "재위촉일", length = 100)
    private String commission2Alt;

    @jakarta.persistence.Id
    @Column(name = "해촉일", length = 100)
    private String colUnnamed9;

    @jakarta.persistence.Id
    @Column(name = "직책코드", length = 100)
    private String positionCode;

    @jakarta.persistence.Id
    @Column(name = "내근여부", length = 100)
    private String Yn;

    @jakarta.persistence.Id
    @Column(name = "수금지점", length = 100)
    private String SubBranchCode2;

    @jakarta.persistence.Id
    @Column(name = "수금지점명", length = 100)
    private String SubBranchName2;

    @jakarta.persistence.Id
    @Column(name = "수금설계사", length = 100)
    private String colUnnamed10;

    @jakarta.persistence.Id
    @Column(name = "수금방법", length = 100)
    private String collectionMethod;

    @jakarta.persistence.Id
    @Column(name = "신계약성립월도", length = 100)
    private String contractAlt;

    @jakarta.persistence.Id
    @Column(name = "실적용점포", length = 100)
    private String performance2Store;

    @jakarta.persistence.Id
    @Column(name = "유지수수료")
    private Long maintenanceCommission;

    @jakarta.persistence.Id
    @Column(name = "보장성보험수수료환수")
    private Long InsuranceCommissionRefund;

    @jakarta.persistence.Id
    @Column(name = "일시납환수")
    private Long Refund;

    @jakarta.persistence.Id
    @Column(name = "간접비환수")
    private Long Refund2;

    @jakarta.persistence.Id
    @Column(name = "선지급수수료1환수")
    private Long advancePaymentCommission1Refund;

    @jakarta.persistence.Id
    @Column(name = "경과규정환수")
    private Long RuleRefund;

    @jakarta.persistence.Id
    @Column(name = "성과수수료환수_2021이후")
    private Long performanceCommissionRefund_2021;

    @jakarta.persistence.Id
    @Column(name = "성과수수료환수_구")
    private Long performanceCommissionRefund;

    @jakarta.persistence.Id
    @Column(name = "성과수수료환수_2020이전")
    private Long performanceCommissionRefund_2020;

    @jakarta.persistence.Id
    @Column(name = "임차지원수수료")
    private Long Commission;

    @jakarta.persistence.Id
    @Column(name = "임차환수")
    private Long Refund3;

    @jakarta.persistence.Id
    @Column(name = "유지수수료환수")
    private Long maintenanceCommissionRefund;

    @jakarta.persistence.Id
    @Column(name = "성과수수료")
    private Long performanceCommission;

    @jakarta.persistence.Id
    @Column(name = "선지급수수료2환수")
    private Long advancePaymentCommission2Refund;

    @jakarta.persistence.Id
    @Column(name = "모집수수료환수")
    private Long CommissionRefund;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String storeCode;
        private String closingMonth;
        private String insuranceTypeCode;
        private String productName;
        private String productGroup;
        private String contractStatusCode;
        private String contractStatus;
        private String paymentCycle;
        private String paymentCycleName;
        private String colUnnamed;
        private String colUnnamed2;
        private Long contract;
        private Long totalPremium;
        private String contractDate;
        private String expiryDate;
        private String colUnnamed3;
        private Long colUnnamed4;
        private Long colUnnamed5;
        private Long Conversion;
        private Long installment;
        private Long maintenanceConversion;
        private Long refundConversion;
        private String Channel;
        private String colUnnamed6;
        private String Name;
        private String SubBranchCode;
        private String SubBranchName;
        private String Team;
        private String colUnnamed7;
        private String colUnnamed8;
        private String Name2;
        private String commission2;
        private String commission2Alt;
        private String colUnnamed9;
        private String positionCode;
        private String Yn;
        private String SubBranchCode2;
        private String SubBranchName2;
        private String colUnnamed10;
        private String collectionMethod;
        private String contractAlt;
        private String performance2Store;
        private Long maintenanceCommission;
        private Long InsuranceCommissionRefund;
        private Long Refund;
        private Long Refund2;
        private Long advancePaymentCommission1Refund;
        private Long RuleRefund;
        private Long performanceCommissionRefund_2021;
        private Long performanceCommissionRefund;
        private Long performanceCommissionRefund_2020;
        private Long Commission;
        private Long Refund3;
        private Long maintenanceCommissionRefund;
        private Long performanceCommission;
        private Long advancePaymentCommission2Refund;
        private Long CommissionRefund;
    }
}