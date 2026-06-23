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
@Table(name = "유지수수료규정")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(MaintenanceCommissionRule.Id.class)
public class MaintenanceCommissionRule {

    @jakarta.persistence.Id
    @Column(name = "본부", length = 10)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "지사", length = 10)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 20)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "보험사구분", length = 6)
    private String insuranceCompanyType;

    @jakarta.persistence.Id
    @Column(name = "상품구분", length = 10)
    private String productType;

    @jakarta.persistence.Id
    @Column(name = "납입기간", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 20)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "지급기준", length = 10)
    private String paymentBasis;

    @jakarta.persistence.Id
    @Column(name = "시작일자", length = 8)
    private String startDate;

    @jakarta.persistence.Id
    @Column(name = "종료일자", length = 8)
    private String endDate;

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Integer seq;

    @Column(name = "총지급회차")
    private Integer totalPaymentInstallment;

    @Column(name = "총지급율")
    private Integer totalPaymentRate;

    @Column(name = "선지급월")
    private Integer advancePaymentMonth;

    @Column(name = "연체")
    private Integer overdue;

    @Column(name = "수금이관")
    private Integer collectionTransfer;

    @Column(name = "보험보증", length = 1)
    private String insuranceGuarantee;

    @Column(name = "초회수수료율")
    private Integer firstCommissionRate;

    @Column(name = "일차년지급율")
    private Integer PaymentRate;

    @Column(name = "이차년지급율")
    private Integer PaymentRate2;

    @Column(name = "삼차년지급율")
    private Integer PaymentRate3;

    @Column(name = "회차일")
    private Integer installment;

    @Column(name = "회차일율")
    private Integer installmentRate;

    @Column(name = "회차이")
    private Integer installment2;

    @Column(name = "회차이율")
    private Integer installmentRate2;

    @Column(name = "회차삼")
    private Integer installment3;

    @Column(name = "회차삼율")
    private Integer installmentRate3;

    @Column(name = "회차사")
    private Integer installment4;

    @Column(name = "회차사율")
    private Integer installmentRate4;

    @Column(name = "회차오")
    private Integer installment5;

    @Column(name = "회차오율")
    private Integer installmentRate5;

    @Column(name = "종료구분", columnDefinition = "char(1)")
    private String endType;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String headquartersCode;
        private String branchCode;
        private String subBranchCode;
        private String insuranceCompanyCode;
        private String insuranceCompanyType;
        private String productType;
        private String colUnnamed;
        private String productCode;
        private String productName;
        private String paymentBasis;
        private String startDate;
        private String endDate;
        private Integer seq;
    }
}