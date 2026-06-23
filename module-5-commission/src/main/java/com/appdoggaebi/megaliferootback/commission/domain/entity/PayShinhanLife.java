package com.appdoggaebi.megaliferootback.commission.domain.entity;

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
import java.time.LocalDateTime;

@Entity
@Table(name = "Pay_신한생명")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayShinhanLife.Id.class)
public class PayShinhanLife {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "계약코드", length = 50)
    private String contractCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "상태", length = 50)
    private String status;

    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @Column(name = "초회구분", length = 10)
    private String firstPaymentType;

    @Column(name = "조직명", length = 200)
    private String organizationName;

    @Column(name = "모집사원", length = 50)
    private String recruitEmployee;

    @Column(name = "수금사원", length = 50)
    private String collectionEmployee;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "보종", length = 50)
    private String insuranceType;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "환산보험료")
    private Long convertedPremium;

    @Column(name = "최종납입일", length = 10)
    private String lastPaymentDate;

    @Column(name = "신계약환산")
    private Long ContractConversion;

    @Column(name = "모집수당")
    private Long colUnnamed;

    @Column(name = "선지급유지수수료")
    private Long advancePaymentMaintenanceCommission;

    @Column(name = "유지수수료")
    private Long maintenanceCommission;

    @Column(name = "퀄리티수수료")
    private Long Commission;

    @Column(name = "성과수수료환수")
    private Long performanceCommissionRefund;

    @Column(name = "수수료환수")
    private Long commissionRefund;

    @Column(name = "실효후부활")
    private Long colUnnamed2;

    @Column(name = "간접비")
    private Long colUnnamed3;

    @Column(name = "모집계약관리퀄리티")
    private Long SummaryManagement;

    @Column(name = "성과수수료")
    private Long performanceCommission;

    @Column(name = "고능율우대")
    private Long Rate;

    @Column(name = "보장성우대")
    private Long colUnnamed4;

    @Column(name = "생산성유지율보너스")
    private Long MaintenanceRate;

    @Column(name = "계약관리")
    private Long contractManagement;

    @Column(name = "종신우대")
    private Long colUnnamed5;

    @Column(name = "육성수수료")
    private Long Commission2;

    @Column(name = "파트너수수료")
    private Long Commission3;

    @Column(name = "종신연체환수")
    private Long OverdueRefund;

    @Column(name = "종신감액환수")
    private Long Refund;

    @Column(name = "금융형환수")
    private Long Refund2;

    @Column(name = "생산성비례")
    private Long colUnnamed6;

    @Column(name = "임차지원비")
    private Long colUnnamed7;

    @Column(name = "완전판매지원비")
    private Long Sales;

    @Column(name = "인력지원비")
    private Long colUnnamed8;

    @Column(name = "파트너커미션")
    private Long colUnnamed9;

    @Column(name = "환수2015년이후")
    private Long refund2015;

    @Column(name = "감액승환환수")
    private Long Refund3;

    @Column(name = "유지보너스2차년도")
    private Long maintenance2Year;

    @Column(name = "효율수수료")
    private Long RateCommission;

    @Column(name = "합계")
    private Long total;

    @Column(name = "구분", length = 50)
    private String category;

    @Column(name = "상세구분", length = 50)
    private String detailType;

    @Column(name = "원장테이블명", length = 100)
    private String ledgerTableName;

    @Column(name = "비고", length = 250)
    private String remarks;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String contractCode;
        private Long serialNumber;
    }
}