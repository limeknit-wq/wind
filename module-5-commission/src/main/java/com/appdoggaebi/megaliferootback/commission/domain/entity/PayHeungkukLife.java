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
@Table(name = "Pay_흥국생명")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayHeungkukLife.Id.class)
public class PayHeungkukLife {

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

    @Column(name = "성과")
    private Long performance;

    @Column(name = "성과추가")
    private Long performance2;

    @Column(name = "모집")
    private Long colUnnamed;

    @Column(name = "유지선지급")
    private Long maintenanceAdvancePayment;

    @Column(name = "초기지원")
    private Long colUnnamed2;

    @Column(name = "사무지원")
    private Long colUnnamed3;

    @Column(name = "운영지원")
    private Long colUnnamed4;

    @Column(name = "당월계약관리")
    private Long currentMonthContractManagement;

    @Column(name = "당월환수계약관리")
    private Long currentMonthRefundContractManagement;

    @Column(name = "유지선지급환수")
    private Long maintenanceAdvancePaymentRefund;

    @Column(name = "효율가산")
    private Long Rate;

    @Column(name = "환수효율가산")
    private Long refundRate;

    @Column(name = "TopClass장기제휴")
    private Long topClass;

    @Column(name = "보장성판매")
    private Long Sales;

    @Column(name = "변액판매")
    private Long Sales2;

    @Column(name = "수수료정산")
    private Long commissionSettlement;

    @Column(name = "모집_2016년이전")
    private Long col2016;

    @Column(name = "성과_2016년이전")
    private Long performance_2016;

    @Column(name = "보장성판매_2016년이전")
    private Long Sales_2016;

    @Column(name = "변액판매_2016년이전")
    private Long Sales_20162;

    @Column(name = "운영지원_2016년이전")
    private Long col20162;

    @Column(name = "부활수수료")
    private Long Commission;

    @Column(name = "모집성과환수")
    private Long PerformanceRefund;

    @Column(name = "운영지원환수")
    private Long Refund;

    @Column(name = "신계약성과환수")
    private Long ContractPerformanceRefund;

    @Column(name = "전략상품우대")
    private Long strategicProduct;

    @Column(name = "전략상품우대환수")
    private Long strategicProductRefund;

    @Column(name = "장기INC")
    private Long INC;

    @Column(name = "장기INC환수")
    private Long INCRefund;

    @Column(name = "합계")
    private Long total;

    @Column(name = "지급용_운영지원")
    private Long payment;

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

    @Column(name = "유지관리인센티브")
    private Long maintenanceManagement;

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