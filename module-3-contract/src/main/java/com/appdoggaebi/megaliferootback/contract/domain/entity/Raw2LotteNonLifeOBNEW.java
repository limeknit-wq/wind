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
@Table(name = "RAW2_롯데손보_일반_NEW")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2LotteNonLifeOBNEW.Id.class)
public class Raw2LotteNonLifeOBNEW {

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
    @Column(name = "실적일자", length = 10)
    private String performance2DateValue;

    @jakarta.persistence.Id
    @Column(name = "영수일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Long installment;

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
    private String colUnnamed2;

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
        private Long installment;
        private String Category;
        private String colUnnamed;
        private Long Premium;
        private Long modifiedConversionPerformance2;
        private BigDecimal paymentRate;
        private Long commission;
        private String agent;
        private String colUnnamed2;
    }
}