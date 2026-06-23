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
@Table(name = "Pay_현대라이프")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayHyundaiLife.Id.class)
public class PayHyundaiLife {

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

    @Column(name = "상품명", length = 500)
    private String productName;

    @Column(name = "보종", length = 50)
    private String insuranceType;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "환산보험료")
    private Long convertedPremium;

    @Column(name = "최종납입일", length = 10)
    private String lastPaymentDate;

    @Column(name = "효율커미션")
    private Long Rate;

    @Column(name = "보장성우대")
    private Long colUnnamed;

    @Column(name = "임차지원")
    private Long colUnnamed2;

    @Column(name = "계약관리")
    private Long contractManagement;

    @Column(name = "운영지원")
    private Long colUnnamed3;

    @Column(name = "유보커미션")
    private Long colUnnamed4;

    @Column(name = "보장성")
    private Long colUnnamed5;

    @Column(name = "기타")
    private Long etc;

    @Column(name = "분급커미션")
    private Long colUnnamed6;

    @Column(name = "사무실운영")
    private Long colUnnamed7;

    @Column(name = "계약관리환수")
    private Long contractManagementRefund;

    @Column(name = "지급용_임차지원")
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

    @Column(name = "신계약수수료")
    private Long ContractCommission;

    @Column(name = "성과수수료")
    private Long performanceCommission;

    @Column(name = "계약관리수수료")
    private Long contractManagementCommission;

    @Column(name = "신계약수수료_환수")
    private Long ContractCommission_Refund;

    @Column(name = "성과수수료_환수")
    private Long performanceCommission_Refund;

    @Column(name = "계약관리수수료_환수")
    private Long contractManagementCommission_Refund;

    @Column(name = "합계")
    private Long total;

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