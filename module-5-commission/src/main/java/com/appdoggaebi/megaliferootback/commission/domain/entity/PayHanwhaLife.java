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
@Table(name = "Pay_한화생명")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayHanwhaLife.Id.class)
public class PayHanwhaLife {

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

    @Column(name = "마감일자", length = 10)
    private String closingDate;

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

    @Column(name = "초년도모집")
    private Long firstYearRecruitment;

    @Column(name = "고객관리")
    private Long customerManagement;

    @Column(name = "생산성PDB")
    private Long productivityPdb;

    @Column(name = "보장실적우대")
    private Long guaranteePerformancePreferred;

    @Column(name = "유지PB1205이후")
    private Long maintenancePbAfter1205;

    @Column(name = "유지PB1205이전")
    private Long maintenancePbBefore1205;

    @Column(name = "등급GB")
    private Long gradeGb;

    @Column(name = "전략상품")
    private Long strategicProduct;

    @Column(name = "RC")
    private Long rc;

    @Column(name = "선지급환수")
    private Long advancePaymentRefund;

    @Column(name = "장기유지보너스")
    private Long longTermMaintenanceBonus;

    @Column(name = "환수부활")
    private Long refundRevival;

    @Column(name = "운영사무부활")
    private Long operationOfficeRevival;

    @Column(name = "성과보너스환수")
    private Long performanceBonusRefund;

    @Column(name = "모집환수")
    private Long recruitmentRefund;

    @Column(name = "시그니처모집환수")
    private Long signatureRecruitmentRefund;

    @Column(name = "시그니처형13회모집환수")
    private Long signatureType13RecruitmentRefund;

    @Column(name = "FYC_RC환수")
    private Long fycRcRefund;

    @Column(name = "생산성PDB환수")
    private Long productivityPdbRefund;

    @Column(name = "운영사무환수")
    private Long operationOfficeRefund;

    @Column(name = "성과보너스")
    private Long performanceBonus;

    @Column(name = "시그니처형13회모집")
    private Long signatureType13Recruitment;

    @Column(name = "시그니처형고객관리")
    private Long signatureCustomerManagement;

    @Column(name = "프로모션모집환수")
    private Long promotionRecruitmentRefund;

    @Column(name = "시그니처파트너환수")
    private Long signaturePartnerRefund;

    @Column(name = "프로모션형고객관리")
    private Long promotionCustomerManagement;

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