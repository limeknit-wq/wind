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
@Table(name = "RAW2_롯데손보_일반성과")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2LotteNonLifeOBPerformance.Id.class)
public class Raw2LotteNonLifeOBPerformance {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 100)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "실적일자", length = 8)
    private String performance2DateValue;

    @jakarta.persistence.Id
    @Column(name = "영수일자", length = 8)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 100)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 200)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "종목구분", length = 50)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "가계비가계", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "수입보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "수납보험료")
    private Long collectionPremium;

    @jakarta.persistence.Id
    @Column(name = "수정환산실적")
    private Long modifiedConversionPerformance2;

    @jakarta.persistence.Id
    @Column(name = "지급율")
    private Long paymentRate;

    @jakarta.persistence.Id
    @Column(name = "수수료")
    private Long commission;

    @jakarta.persistence.Id
    @Column(name = "사용인", length = 8)
    private String agent;

    @jakarta.persistence.Id
    @Column(name = "소속대리점", length = 8)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "계열사실적", length = 8)
    private String Performance2;

    @jakarta.persistence.Id
    @Column(name = "범위증번", length = 8)
    private String policyNumberAlt;

    @jakarta.persistence.Id
    @Column(name = "출재수수료율")
    private Long CommissionRate;

    @jakarta.persistence.Id
    @Column(name = "인정실적금액")
    private Long Performance2Amount;

    @jakarta.persistence.Id
    @Column(name = "인정제외실적금액")
    private Long Performance2Amount2;

    @jakarta.persistence.Id
    @Column(name = "성과지급율")
    private Long performancePaymentRate;

    @jakarta.persistence.Id
    @Column(name = "건별성과수수료")
    private Long perCasePerformanceCommission;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String contractorName;
        private String performance2DateValue;
        private String DateValue;
        private String productCode;
        private String productName;
        private Integer paymentInstallment;
        private String Category;
        private String colUnnamed;
        private Long Premium;
        private Long collectionPremium;
        private Long modifiedConversionPerformance2;
        private Long paymentRate;
        private Long commission;
        private String agent;
        private String colUnnamed2;
        private String Performance2;
        private String policyNumberAlt;
        private Long CommissionRate;
        private Long Performance2Amount;
        private Long Performance2Amount2;
        private Long performancePaymentRate;
        private Long perCasePerformanceCommission;
    }
}