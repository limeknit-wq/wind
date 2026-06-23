package com.appdoggaebi.megaliferootback.contract.domain.entity;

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

@Entity
@Table(name = "RAW2_KDB생명_환수마감후철회건별")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2KdbLifeRefundClosingHChHPerCase.Id.class)
public class Raw2KdbLifeRefundClosingHChHPerCase {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "계약번호", length = 50)
    private String contractNumber;

    @jakarta.persistence.Id
    @Column(name = "모집설계사", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "환수구분코드명", length = 50)
    private String refundTypeCodeName;

    @jakarta.persistence.Id
    @Column(name = "환수환산월초성적")
    private Long refundConversion;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "유지회차")
    private Long maintenanceInstallment;

    @jakarta.persistence.Id
    @Column(name = "지급환산월초성적")
    private Long paymentConversion;

    @jakarta.persistence.Id
    @Column(name = "환수모집수수료")
    private Long refundCommission;

    @jakarta.persistence.Id
    @Column(name = "감액후환산월초성적")
    private Long Conversion;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "상품대분류", length = 50)
    private String productMajorCategory;

    @jakarta.persistence.Id
    @Column(name = "상품중분류", length = 50)
    private String productMiddleCategory;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "연금전환지원수수료환수")
    private Long CommissionRefund;

    @jakarta.persistence.Id
    @Column(name = "전략상품지원수수료환수")
    private Long strategicProductCommissionRefund;

    @jakarta.persistence.Id
    @Column(name = "성과수수료환수")
    private Long performanceCommissionRefund;

    @jakarta.persistence.Id
    @Column(name = "보장성판매수수료환수")
    private Long SalesCommissionRefund;

    @jakarta.persistence.Id
    @Column(name = "부속약정수수료환수")
    private Long CommissionRefund2;

    @jakarta.persistence.Id
    @Column(name = "일시납지원비환수")
    private Long Refund;

    @jakarta.persistence.Id
    @Column(name = "실손의료비수수료환수")
    private Long CommissionRefund3;

    @jakarta.persistence.Id
    @Column(name = "고성과지원수수료환수")
    private Long performanceCommissionRefundAlt;

    @jakarta.persistence.Id
    @Column(name = "생산성향상수수료환수")
    private Long CommissionRefund4;

    @jakarta.persistence.Id
    @Column(name = "영업활성화수수료환수")
    private Long CommissionRefund5;

    @jakarta.persistence.Id
    @Column(name = "파트너쉽수수료환수")
    private Long CommissionRefund6;

    @jakarta.persistence.Id
    @Column(name = "유지성과수수료환수")
    private Long maintenancePerformanceCommissionRefund;

    @jakarta.persistence.Id
    @Column(name = "차익거래수수료환수")
    private Long TransactionCommissionRefund;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String contractNumber;
        private String colUnnamed;
        private String refundTypeCodeName;
        private Long refundConversion;
        private String contractDate;
        private Long maintenanceInstallment;
        private Long paymentConversion;
        private Long refundCommission;
        private Long Conversion;
        private Long totalPremium;
        private String productMajorCategory;
        private String productMiddleCategory;
        private String productCode;
        private Long CommissionRefund;
        private Long strategicProductCommissionRefund;
        private Long performanceCommissionRefund;
        private Long SalesCommissionRefund;
        private Long CommissionRefund2;
        private Long Refund;
        private Long CommissionRefund3;
        private Long performanceCommissionRefundAlt;
        private Long CommissionRefund4;
        private Long CommissionRefund5;
        private Long CommissionRefund6;
        private Long maintenancePerformanceCommissionRefund;
        private Long TransactionCommissionRefund;
    }
}