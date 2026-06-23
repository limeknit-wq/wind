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
@Table(name = "Pay_KB생명")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayKbLife.Id.class)
public class PayKbLife {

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

    @Column(name = "기본수수료_초년도")
    private Long Commission_Year;

    @Column(name = "기본수수료_2차년도")
    private Long Commission_2Year;

    @Column(name = "기본수수료_3차년도")
    private Long Commission_3Year;

    @Column(name = "장기유지")
    private Long maintenanceAlt;

    @Column(name = "고성과GA")
    private Long PerformanceGA;

    @Column(name = "특정상품보너스")
    private Long Product;

    @Column(name = "구_푸르덴셜_초년도")
    private Long Year;

    @Column(name = "구_푸르덴셜_2차년도")
    private Long col2Year;

    @Column(name = "구_푸르덴셜_3차년도")
    private Long col3Year;

    @Column(name = "구_푸르덴셜_PI")
    private Long PI;

    @Column(name = "구_푸르덴셜_LTPI")
    private Long LTPI;

    @Column(name = "구_푸르덴셜_장기유지")
    private Long Maintenance2;

    @Column(name = "구_푸르덴셜_건강특약특별보너스")
    private Long By;

    @Column(name = "구_푸르덴셜_장기")
    private Long colUnnamed2;

    @Column(name = "구_KB_기본수수료")
    private Long KB_Commission;

    @Column(name = "구_KB_특정상품수수료")
    private Long KB_ProductCommission;

    @Column(name = "구_KB_성과수수료")
    private Long KB_PerformanceCommission;

    @Column(name = "구_KB_PC_운영")
    private Long KB_PC;

    @Column(name = "구_KB_보장성우대")
    private Long KB;

    @Column(name = "합계")
    private Long total;

    @Column(name = "모집")
    private Long colUnnamed3;

    @Column(name = "유지")
    private Long maintenance;

    @Column(name = "선지급")
    private Long advancePayment;

    @Column(name = "성과")
    private Long performance;

    @Column(name = "임차대체")
    private Long colUnnamed4;

    @Column(name = "보장성우대_201604이전")
    private Long col201604;

    @Column(name = "보장성우대_201605이후")
    private Long col201605;

    @Column(name = "운영수수료")
    private Long Commission;

    @Column(name = "선지급_2차년도")
    private Long advancePayment_2Year;

    @Column(name = "지급용_운영수수료")
    private Long payment_Commission;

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