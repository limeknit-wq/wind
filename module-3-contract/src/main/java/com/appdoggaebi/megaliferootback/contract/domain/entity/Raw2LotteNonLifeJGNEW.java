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
@Table(name = "RAW2_롯데손보_장기_NEW")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2LotteNonLifeJGNEW.Id.class)
public class Raw2LotteNonLifeJGNEW {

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
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "보험시기", length = 50)
    private String insurance;

    @jakarta.persistence.Id
    @Column(name = "실적일자", length = 50)
    private String performance2DateValue;

    @jakarta.persistence.Id
    @Column(name = "납입방법", length = 50)
    private String paymentMethod;

    @jakarta.persistence.Id
    @Column(name = "납기", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Long installment;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "납입방법2", length = 100)
    private String paymentMethod2;

    @jakarta.persistence.Id
    @Column(name = "승환계약")
    private Long Contract;

    @jakarta.persistence.Id
    @Column(name = "자기계약")
    private Long Contract2;

    @jakarta.persistence.Id
    @Column(name = "모집수당")
    private Long colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "유지수당")
    private Long maintenance;

    @jakarta.persistence.Id
    @Column(name = "수금수당")
    private Long colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "계약관리수당")
    private Long contractManagement;

    @jakarta.persistence.Id
    @Column(name = "성과수당")
    private Long performance;

    @jakarta.persistence.Id
    @Column(name = "영수보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "월납환산")
    private Long Conversion;

    @jakarta.persistence.Id
    @Column(name = "신계약환산")
    private Long ContractConversion;

    @jakarta.persistence.Id
    @Column(name = "계약관리환산")
    private Long contractManagementConversion;

    @jakarta.persistence.Id
    @Column(name = "소득구분", length = 50)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "사용인", length = 50)
    private String agent;

    @jakarta.persistence.Id
    @Column(name = "소속대리점", length = 50)
    private String colUnnamed4;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String contractorName;
        private String productCode;
        private String productName;
        private String insurance;
        private String performance2DateValue;
        private String paymentMethod;
        private String colUnnamed;
        private Long installment;
        private String contractStatus;
        private String paymentMethod2;
        private Long Contract;
        private Long Contract2;
        private Long colUnnamed2;
        private Long maintenance;
        private Long colUnnamed3;
        private Long contractManagement;
        private Long performance;
        private Long Premium;
        private Long Conversion;
        private Long ContractConversion;
        private Long contractManagementConversion;
        private String Category;
        private String agent;
        private String colUnnamed4;
    }
}