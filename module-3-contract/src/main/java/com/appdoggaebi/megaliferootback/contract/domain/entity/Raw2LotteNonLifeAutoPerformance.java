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
import java.math.BigDecimal;

@Entity
@Table(name = "RAW2_롯데손보_자동차성과")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2LotteNonLifeAutoPerformance.Id.class)
public class Raw2LotteNonLifeAutoPerformance {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "차량번호", length = 50)
    private String vehicleNumber;

    @jakarta.persistence.Id
    @Column(name = "실적일자", length = 10)
    private String performance2DateValue;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "물건구분", length = 50)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "금종구분", length = 50)
    private String Category2;

    @jakarta.persistence.Id
    @Column(name = "책임보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "임의보험료")
    private Long Premium2;

    @jakarta.persistence.Id
    @Column(name = "보험료합계")
    private Long premiumTotal;

    @jakarta.persistence.Id
    @Column(name = "수정환산실적")
    private Long modifiedConversionPerformance2;

    @jakarta.persistence.Id
    @Column(name = "지급율", precision = 10, scale = 4)
    private BigDecimal paymentRate;

    @jakarta.persistence.Id
    @Column(name = "수수료")
    private Long commission;

    @jakarta.persistence.Id
    @Column(name = "사용인", length = 50)
    private String agent;

    @jakarta.persistence.Id
    @Column(name = "소속대리점", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "보험시기", length = 10)
    private String insurance;

    @jakarta.persistence.Id
    @Column(name = "분납회차", length = 10)
    private String Installment;

    @jakarta.persistence.Id
    @Column(name = "지역군", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "수금방법", length = 100)
    private String collectionMethod;

    @jakarta.persistence.Id
    @Column(name = "처리구분", length = 10)
    private String processingCategory;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String contractorName;
        private String vehicleNumber;
        private String performance2DateValue;
        private String productCode;
        private String productName;
        private String Category;
        private String Category2;
        private Long Premium;
        private Long Premium2;
        private Long premiumTotal;
        private Long modifiedConversionPerformance2;
        private BigDecimal paymentRate;
        private Long commission;
        private String agent;
        private String colUnnamed;
        private String insurance;
        private String Installment;
        private String colUnnamed2;
        private String collectionMethod;
        private String processingCategory;
    }
}