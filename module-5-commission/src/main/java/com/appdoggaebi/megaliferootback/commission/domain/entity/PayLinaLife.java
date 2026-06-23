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
@Table(name = "Pay_라이나생명")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayLinaLife.Id.class)
public class PayLinaLife {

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

    @Column(name = "모집수수료")
    private Long Commission;

    @Column(name = "계약서비스")
    private Long contract;

    @Column(name = "신계약성과")
    private Long ContractPerformance;

    @Column(name = "유지성과")
    private Long maintenancePerformance;

    @Column(name = "사무지원")
    private Long colUnnamed;

    @Column(name = "장기이익")
    private Long colUnnamed2;

    @Column(name = "환수모집수수료")
    private Long refundCommission;

    @Column(name = "계약환수")
    private Long contractRefund;

    @Column(name = "유지성과환수")
    private Long maintenancePerformanceRefund;

    @Column(name = "신계약성과환수")
    private Long ContractPerformanceRefund;

    @Column(name = "사무지원환수")
    private Long Refund;

    @Column(name = "장기이익환수")
    private Long Refund2;

    @Column(name = "GA파트너수수료1")
    private Long gACommission1;

    @Column(name = "GA파트너수수료2")
    private Long gACommission2;

    @Column(name = "유지성과보너스")
    private Long maintenancePerformanceBonus;

    @Column(name = "선지급환수")
    private Long advancePaymentRefund;

    @Column(name = "전략상품_유지성과보너스")
    private Long strategicProduct_MaintenancePerformanceBonus;

    @Column(name = "전략상품_유지성과보너스환수")
    private Long strategicProduct_MaintenancePerformanceBonusRefund;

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