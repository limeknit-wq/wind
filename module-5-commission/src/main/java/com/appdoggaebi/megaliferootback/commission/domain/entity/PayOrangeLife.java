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
@Table(name = "Pay_오렌지라이프")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayOrangeLife.Id.class)
public class PayOrangeLife {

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

    @Column(name = "모집사원", length = 50)
    private String recruitEmployee;

    @Column(name = "수금사원", length = 50)
    private String collectionEmployee;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @Column(name = "보종코드", length = 50)
    private String insuranceTypeCode;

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

    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @Column(name = "납입기간", length = 50)
    private String colUnnamed;

    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @Column(name = "모집선지급")
    private Long AdvancePayment;

    @Column(name = "모집분급")
    private Long colUnnamed2;

    @Column(name = "계약서비스")
    private Long contract;

    @Column(name = "장기우대")
    private Long colUnnamed3;

    @Column(name = "생산성유지")
    private Long Maintenance;

    @Column(name = "운영수수료")
    private Long Commission;

    @Column(name = "장기고성과")
    private Long Performance;

    @Column(name = "성과효율재산입")
    private Long performanceRate;

    @Column(name = "운영수수료재산입")
    private Long Commission2;

    @Column(name = "장기고성과재산입")
    private Long Performance2;

    @Column(name = "성과효율환수")
    private Long performanceRateRefund;

    @Column(name = "운영수수료환수")
    private Long CommissionRefund;

    @Column(name = "장기고성과환수")
    private Long PerformanceRefund;

    @Column(name = "유지효율수수료")
    private Long maintenanceRateCommission;

    @Column(name = "계약관리수수료환수")
    private Long contractManagementCommissionRefund;

    @Column(name = "기타수수료")
    private Long otherCommission;

    @Column(name = "장기수금수수료")
    private Long CollectionCommission;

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