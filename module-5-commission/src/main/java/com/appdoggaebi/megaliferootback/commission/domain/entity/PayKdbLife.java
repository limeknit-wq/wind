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
@Table(name = "Pay_KDB생명")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayKdbLife.Id.class)
public class PayKdbLife {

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

    @Column(name = "성과수수료")
    private Long performanceCommission;

    @Column(name = "고성과우대")
    private Long Performance;

    @Column(name = "보장성판매수수료")
    private Long SalesCommission;

    @Column(name = "모집효율수당")
    private Long Rate;

    @Column(name = "모집유지부활")
    private Long Maintenance;

    @Column(name = "연금전환지원비")
    private Long colUnnamed;

    @Column(name = "일시납지원비")
    private Long colUnnamed2;

    @Column(name = "오버라이드")
    private Long colUnnamed3;

    @Column(name = "유지율보너스")
    private Long maintenanceRate;

    @Column(name = "전략상품지원")
    private Long strategicProduct;

    @Column(name = "장기유지")
    private Long Maintenance2;

    @Column(name = "사무지원")
    private Long colUnnamed4;

    @Column(name = "대출")
    private Long colUnnamed5;

    @Column(name = "시책비부속약정")
    private Long colUnnamed6;

    @Column(name = "선지원수수료")
    private Long Commission;

    @Column(name = "활성화지원")
    private Long colUnnamed7;

    @Column(name = "해지모집환수")
    private Long RecruitmentRefund;

    @Column(name = "모집철회환수")
    private Long Refund;

    @Column(name = "승환환수")
    private Long Refund2;

    @Column(name = "선지원정산")
    private Long Settlement;

    @Column(name = "기타지급")
    private Long etcPayment;

    @Column(name = "모집미유지")
    private Long Maintenance3;

    @Column(name = "선지원환수")
    private Long Refund3;

    @Column(name = "분할환수")
    private Long Refund4;

    @Column(name = "카드납수수료")
    private Long Commission2;

    @Column(name = "성과수수료환수201506까지")
    private Long performanceCommissionRefund201506;

    @Column(name = "연금전환지원수수료환수")
    private Long CommissionRefund;

    @Column(name = "카드납환수")
    private Long Refund5;

    @Column(name = "성과수수료환수201507이후")
    private Long performanceCommissionRefund201507;

    @Column(name = "보장성판매수수료환수")
    private Long SalesCommissionRefund;

    @Column(name = "기타환수")
    private Long etcRefund;

    @Column(name = "고성과우대환수")
    private Long PerformanceRefund;

    @Column(name = "부속약정2환수")
    private Long col2Refund;

    @Column(name = "고성과지원수수료")
    private Long performanceCommissionAlt;

    @Column(name = "감액환수")
    private Long Refund6;

    @Column(name = "일시납지원비환수")
    private Long Refund7;

    @Column(name = "영업활성화수수료환수")
    private Long CommissionRefund2;

    @Column(name = "실손의료비수수료")
    private Long Commission3;

    @Column(name = "유지성과보너스")
    private Long maintenancePerformanceBonus;

    @Column(name = "유지성과환수")
    private Long maintenancePerformanceRefund;

    @Column(name = "차익거래수수료환수")
    private Long TransactionCommissionRefund;

    @Column(name = "합계")
    private Long total;

    @Column(name = "지급용_사무지원")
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