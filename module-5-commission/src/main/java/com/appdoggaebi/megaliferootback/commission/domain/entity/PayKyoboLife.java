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
@Table(name = "Pay_교보생명")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayKyoboLife.Id.class)
public class PayKyoboLife {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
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

    @Column(name = "효율성적")
    private Long Rate;

    @Column(name = "DGAP")
    private Long dgap;

    @Column(name = "최종납입일", length = 10)
    private String lastPaymentDate;

    @Column(name = "고객설계")
    private Long customer;

    @Column(name = "장기제휴가산")
    private Long colUnnamed;

    @Column(name = "고객서비스")
    private Long customer2;

    @Column(name = "고객서비스재지급")
    private Long customerPayment;

    @Column(name = "성과")
    private Long performance;

    @Column(name = "퀄리티")
    private Long colUnnamed2;

    @Column(name = "오버라이딩")
    private Long colUnnamed3;

    @Column(name = "로얄오피스")
    private Long colUnnamed4;

    @Column(name = "OA")
    private Long oa;

    @Column(name = "환수")
    private Long refund;

    @Column(name = "선지급수당환수")
    private Long advancePaymentRefund;

    @Column(name = "합계")
    private Long total;

    @Column(name = "지급용_운영커미션")
    private Long payment;

    @Column(name = "고성과우대")
    private Long performanceAlt;

    @Column(name = "유지성과수수료")
    private Long maintenancePerformanceCommission;

    @Column(name = "파트너GA수수료")
    private Long GACommission;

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