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
@Table(name = "RAW2_KB생명_신규비례환수")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2KbLifeSGBRRefund.Id.class)
public class Raw2KbLifeSGBRRefund {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "업적구분", length = 50)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "모집사원", length = 50)
    private String recruitEmployee;

    @jakarta.persistence.Id
    @Column(name = "수금사원", length = 50)
    private String collectionEmployee;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 50)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "보종코드", length = 50)
    private String insuranceTypeCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "보험료")
    private Long premium;

    @jakarta.persistence.Id
    @Column(name = "합계성적")
    private Long total;

    @jakarta.persistence.Id
    @Column(name = "최종납입월도", length = 50)
    private String lastPaymentMonth;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Long installment;

    @jakarta.persistence.Id
    @Column(name = "기본수수료")
    private Long Commission;

    @jakarta.persistence.Id
    @Column(name = "모집수수료")
    private Long Commission2;

    @jakarta.persistence.Id
    @Column(name = "유지수수료")
    private Long maintenanceCommission;

    @jakarta.persistence.Id
    @Column(name = "선지급수수료")
    private Long advancePaymentCommission;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "납입방법", length = 50)
    private String paymentMethod;

    @jakarta.persistence.Id
    @Column(name = "납입기간", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "상품구분", length = 50)
    private String productType;

    @jakarta.persistence.Id
    @Column(name = "최초성적")
    private Long colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "보장성우대FC")
    private Long FC;

    @jakarta.persistence.Id
    @Column(name = "보장성우대환수FC")
    private Long RefundFC;

    @jakarta.persistence.Id
    @Column(name = "성과수수료환수")
    private Long performanceCommissionRefund;

    @jakarta.persistence.Id
    @Column(name = "정산성적")
    private Long settlement;

    @jakarta.persistence.Id
    @Column(name = "성과수수료환수_전체")
    private Long performanceCommissionRefund2;

    @jakarta.persistence.Id
    @Column(name = "운영수수료환수")
    private Long CommissionRefund;

    @jakarta.persistence.Id
    @Column(name = "상품분류", length = 50)
    private String productClassification;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 50)
    private String insuranceType;

    @jakarta.persistence.Id
    @Column(name = "선지급_2차년도")
    private Long advancePayment_2Year;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String Category;
        private String recruitEmployee;
        private String collectionEmployee;
        private String contractDate;
        private String insuranceTypeCode;
        private String productName;
        private Long premium;
        private Long total;
        private String lastPaymentMonth;
        private Long installment;
        private Long Commission;
        private Long Commission2;
        private Long maintenanceCommission;
        private Long advancePaymentCommission;
        private String contractorName;
        private String paymentMethod;
        private String colUnnamed;
        private String productType;
        private Long colUnnamed2;
        private Long FC;
        private Long RefundFC;
        private Long performanceCommissionRefund;
        private Long settlement;
        private Long performanceCommissionRefund2;
        private Long CommissionRefund;
        private String productClassification;
        private String insuranceType;
        private Long advancePayment_2Year;
    }
}