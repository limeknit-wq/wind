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
@Table(name = "Pay_현대해상")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayHyundaiMarine.Id.class)
public class PayHyundaiMarine {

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

    @Column(name = "계약자명", length = 100)
    private String contractorName;

    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @Column(name = "상품구분", length = 20)
    private String productType;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "차량번호", length = 50)
    private String vehicleNumber;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "환산보험료")
    private Long convertedPremium;

    @Column(name = "최종납입일", length = 10)
    private String lastPaymentDate;

    @Column(name = "GA성과수수료")
    private Long gAPerformanceCommission;

    @Column(name = "장기신계약")
    private Long Contract;

    @Column(name = "장기계속비례")
    private Long colUnnamed;

    @Column(name = "자동차비례")
    private Long auto;

    @Column(name = "전문자동차성과")
    private Long SmsPerformance;

    @Column(name = "일반비례")
    private Long colUnnamed2;

    @Column(name = "일반보험성과")
    private Long InsurancePerformance;

    @Column(name = "퇴직연금")
    private Long colUnnamed3;

    @Column(name = "대출수당")
    private Long colUnnamed4;

    @Column(name = "DM발송비공제")
    private Long dMDeduction;

    @Column(name = "공통휴대폰공제")
    private Long MobileDeduction;

    @Column(name = "자동차구상권공제")
    private Long autoDeduction;

    @Column(name = "미수금")
    private Long colUnnamed5;

    @Column(name = "합계")
    private Long total;

    @Column(name = "수금수수료")
    private Long collectionCommission;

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