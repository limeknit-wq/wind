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
@Table(name = "Pay_DGB생명")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayDgbLife.Id.class)
public class PayDgbLife {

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

    @Column(name = "최종납입일", length = 10)
    private String lastPaymentDate;

    @Column(name = "성과")
    private Long performance;

    @Column(name = "계약관리")
    private Long contractManagement;

    @Column(name = "업적장려")
    private Long colUnnamed;

    @Column(name = "기타수수료")
    private Long otherCommission;

    @Column(name = "환수")
    private Long refund;

    @Column(name = "선지급수수료환수")
    private Long advancePaymentCommissionRefund;

    @Column(name = "선지급수수료2환수")
    private Long advancePaymentCommission2Refund;

    @Column(name = "성과수수료환수")
    private Long performanceCommissionRefund;

    @Column(name = "일시납수수료환수")
    private Long CommissionRefund;

    @Column(name = "계약관련수수료환수")
    private Long contractRelatedCommissionRefund;

    @Column(name = "정산P부치환수")
    private Long settlementPRefund;

    @Column(name = "계약관리수수료환수")
    private Long contractManagementCommissionRefund;

    @Column(name = "일시납수수료")
    private Long Commission;

    @Column(name = "간접비환수")
    private Long refundAlt;

    @Column(name = "정산P환수")
    private Long settlementPRefund2;

    @Column(name = "기타환수1")
    private Long etcRefund1;

    @Column(name = "기타환수2")
    private Long etcRefund2;

    @Column(name = "기타환수3")
    private Long etcRefund3;

    @Column(name = "합계")
    private Long total;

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