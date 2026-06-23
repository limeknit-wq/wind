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
@Table(name = "Pay_푸르덴셜생명")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayPrudentialLife.Id.class)
public class PayPrudentialLife {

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

    @Column(name = "수수료_초년도")
    private Long commission_Year;

    @Column(name = "수수료_2차년도")
    private Long commission_2Year;

    @Column(name = "수수료_3차년도")
    private Long commission_3Year;

    @Column(name = "수수료_4차년도")
    private Long commission_4Year;

    @Column(name = "장기유지보너스")
    private Long longTermMaintenanceBonus;

    @Column(name = "KB라이프_초년도기본")
    private Long kB_Year;

    @Column(name = "KB라이프_장기유지")
    private Long kB_Maintenance;

    @Column(name = "KB라이프_고성과GA")
    private Long kB_PerformanceGA;

    @Column(name = "KB라이프_특정상품보너스")
    private Long kB_Product;

    @Column(name = "합계")
    private Long total;

    @Column(name = "장기수수료")
    private Long Commission;

    @Column(name = "계약유지")
    private Long contractMaintenance;

    @Column(name = "PB")
    private Long pb;

    @Column(name = "PI")
    private Long pi;

    @Column(name = "OA")
    private Long oa;

    @Column(name = "LTPI")
    private Long ltpi;

    @Column(name = "건강특약특별보너스")
    private Long By;

    @Column(name = "커미션")
    private Long colUnnamed;

    @Column(name = "RYC")
    private Long ryc;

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