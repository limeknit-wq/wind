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
@Table(name = "Pay_미래에셋생명")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayMiraeAssetLife.Id.class)
public class PayMiraeAssetLife {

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

    @Column(name = "고능율GA")
    private Long RateGA;

    @Column(name = "우수GA")
    private Long GA;

    @Column(name = "계약관리")
    private Long contractManagement;

    @Column(name = "오버라이드")
    private Long colUnnamed;

    @Column(name = "계약유지")
    private Long contractMaintenance;

    @Column(name = "유지우대")
    private Long maintenance;

    @Column(name = "부활")
    private Long colUnnamed2;

    @Column(name = "미유지환수")
    private Long MaintenanceRefund;

    @Column(name = "해지환수")
    private Long Refund;

    @Column(name = "승환")
    private Long colUnnamed3;

    @Column(name = "카드납환수")
    private Long Refund2;

    @Column(name = "BC")
    private Long bc;

    @Column(name = "ISI")
    private Long isi;

    @Column(name = "ISI추가")
    private Long iSI;

    @Column(name = "GAI")
    private Long gai;

    @Column(name = "GAI추가")
    private Long gAI;

    @Column(name = "PB")
    private Long pb;

    @Column(name = "PB추가")
    private Long pB;

    @Column(name = "PB2")
    private Long pb2;

    @Column(name = "PB2추가")
    private Long pB2;

    @Column(name = "PMB")
    private Long pmb;

    @Column(name = "PMB추가")
    private Long pMB;

    @Column(name = "정산2차")
    private Long settlement2;

    @Column(name = "전략종신유지수수료")
    private Long MaintenanceCommission;

    @Column(name = "유지수수료13회차")
    private Long maintenanceCommission13Installment;

    @Column(name = "장기유지수수료")
    private Long MaintenanceCommission2;

    @Column(name = "전략변액종신유지수수료")
    private Long MaintenanceCommission3;

    @Column(name = "전략보장유지수수료")
    private Long MaintenanceCommission4;

    @Column(name = "정기유지수수료")
    private Long MaintenanceCommission5;

    @Column(name = "합계")
    private Long total;

    @Column(name = "지급용_GA관리수수료")
    private Long payment_GAManagementCommission;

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