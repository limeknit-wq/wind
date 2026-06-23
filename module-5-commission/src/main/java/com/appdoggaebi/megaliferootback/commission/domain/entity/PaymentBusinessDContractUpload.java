package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "지급_사업단계약업로드")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class PaymentBusinessDContractUpload {

    @Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @Column(name = "사원코드", length = 15)
    private String employeeCode;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "상품종류", length = 20)
    private String productCategory;

    @Column(name = "보종", length = 20)
    private String insuranceType;

    @Column(name = "계약자", length = 50)
    private String contractor;

    @Column(name = "피보험자", length = 50)
    private String insured;

    @Column(name = "차량번호", length = 50)
    private String vehicleNumber;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "영수일자", length = 10)
    private String DateValue;

    @Column(name = "납입구분", length = 20)
    private String Category;

    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @Column(name = "납입기간", length = 20)
    private String colUnnamed;

    @Column(name = "계약상태", length = 20)
    private String contractStatus;

    @Column(name = "수납상태", length = 20)
    private String collectionStatus;

    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @Column(name = "보험료")
    private Integer premium;

    @Column(name = "환산보험료")
    private Integer convertedPremium;

    @Column(name = "초회수수료")
    private Long firstCommission;

    @Column(name = "유지수수료")
    private Long maintenanceCommission;

    @Column(name = "환수수수료")
    private Long refundCommission;

    @Column(name = "일반성과")
    private Long Performance;

    @Column(name = "자동차비례")
    private Long auto;

    @Column(name = "자동차성과")
    private Long autoPerformance;

    @Column(name = "자동차지급율", precision = 5, scale = 1)
    private BigDecimal autoPaymentRate;

    @Column(name = "FC지급율", precision = 5, scale = 1)
    private BigDecimal fCPaymentRate;

    @Column(name = "팀장지급율", precision = 5, scale = 1)
    private BigDecimal teamPaymentRate;

    @Column(name = "지점장지급율", precision = 5, scale = 1)
    private BigDecimal subBranchCodePaymentRate;

    @Column(name = "본부장지급율", precision = 5, scale = 1)
    private BigDecimal headquartersCodePaymentRate;

    @Column(name = "환수율", precision = 5, scale = 1)
    private BigDecimal refundRate;

    @Column(name = "시책금액")
    private Long Amount;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

}