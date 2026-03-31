package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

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
    @Column(name = "마감일자", length = 10)
    private String closingDate;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "계약코드", length = 50)
    private String contractCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "상태", length = 10)
    private String status;

    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @Column(name = "초회구분", length = 10)
    private String firstType;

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

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "보험료")
    private Long insurancePremium;

    @Column(name = "환산보험료")
    private Long convertedInsurancePremium;

    @Column(name = "최종납입일", length = 10)
    private String lastPaymentDate;

    @Column(name = "초년도모집")
    private Long firstYearRecruit;

    @Column(name = "초년도FYC")
    private Long firstYearFyc;

    @Column(name = "생산성PDB")
    private Long productivityPdb;

    @Column(name = "환수부활")
    private Long refundRevival;

    @Column(name = "유지PB1")
    private Long maintenancePb1;

    @Column(name = "유지PB2")
    private Long maintenancePb2;

    @Column(name = "등급GB")
    private Long gradeGb;

    @Column(name = "운영사무부활")
    private Long operationOfficeRevival;

    @Column(name = "생산성PDB환수")
    private Long productivityPdbRefund;

    @Column(name = "선지급환수")
    private Long advancePaymentRefund;

    @Column(name = "구분", length = 50)
    private String category;

    @Column(name = "상세구분", length = 50)
    private String detailCategory;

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
        private String closingDate;
        private String policyNumber;
        private String contractCode;
        private Long serialNumber;
    }
}
