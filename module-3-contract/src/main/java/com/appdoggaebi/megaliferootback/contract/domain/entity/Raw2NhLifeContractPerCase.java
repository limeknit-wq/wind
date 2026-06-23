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
@Table(name = "RAW2_NH생명_계약건별")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2NhLifeContractPerCase.Id.class)
public class Raw2NhLifeContractPerCase {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "모집자개인번호", length = 50)
    private String recruiterNumber;

    @jakarta.persistence.Id
    @Column(name = "수금자개인번호", length = 50)
    private String collectorNumber;

    @jakarta.persistence.Id
    @Column(name = "모집사무소명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 50)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "납입기간", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "납입일자", length = 10)
    private String paymentDate;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Long paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "월납기준보험료")
    private Long StandardPremium;

    @jakarta.persistence.Id
    @Column(name = "입금환산성적")
    private Long Conversion;

    @jakarta.persistence.Id
    @Column(name = "모집수수료")
    private Long Commission;

    @jakarta.persistence.Id
    @Column(name = "계약관리수수료")
    private Long contractManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "장기유지성과수수료")
    private Long MaintenancePerformanceCommission;

    @jakarta.persistence.Id
    @Column(name = "파트너쉽수수료")
    private Long Commission2;

    @jakarta.persistence.Id
    @Column(name = "환수모집수수료")
    private Long refundCommission;

    @jakarta.persistence.Id
    @Column(name = "정산성적")
    private Long settlement;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "계약상세상태코드", length = 50)
    private String contractDetailStatusCode;

    @jakarta.persistence.Id
    @Column(name = "신계약환산성적")
    private Long ContractConversion;

    @jakarta.persistence.Id
    @Column(name = "입금환산성적연기준")
    private Long ConversionStandard;

    @jakarta.persistence.Id
    @Column(name = "입금환산성적월기준")
    private Long ConversionStandard2;

    @jakarta.persistence.Id
    @Column(name = "환수성적수당기준")
    private Long refundStandard;

    @jakarta.persistence.Id
    @Column(name = "상품군", length = 50)
    private String productGroup;

    @jakarta.persistence.Id
    @Column(name = "수수료유형", length = 150)
    private String commissionType;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 50)
    private String insuranceType;

    @jakarta.persistence.Id
    @Column(name = "상품그룹", length = 30)
    private String product;

    @jakarta.persistence.Id
    @Column(name = "부활일자", length = 20)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "계약거래구분코드", length = 30)
    private String contractTransactionCategoryCode;

    @jakarta.persistence.Id
    @Column(name = "성과수수료")
    private Long performanceCommission;

    @jakarta.persistence.Id
    @Column(name = "기타보장성판매수수료")
    private Long etcSalesCommission;

    @jakarta.persistence.Id
    @Column(name = "초회보험료")
    private Long firstPremium;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String recruiterNumber;
        private String collectorNumber;
        private String Name;
        private String contractorName;
        private String policyNumber;
        private String paymentCycle;
        private String colUnnamed;
        private String contractDate;
        private String paymentDate;
        private Long paymentInstallment;
        private Long StandardPremium;
        private Long Conversion;
        private Long Commission;
        private Long contractManagementCommission;
        private Long MaintenancePerformanceCommission;
        private Long Commission2;
        private Long refundCommission;
        private Long settlement;
        private String productName;
        private String contractDetailStatusCode;
        private Long ContractConversion;
        private Long ConversionStandard;
        private Long ConversionStandard2;
        private Long refundStandard;
        private String productGroup;
        private String commissionType;
        private String insuranceType;
        private String product;
        private String DateValue;
        private String contractTransactionCategoryCode;
        private Long performanceCommission;
        private Long etcSalesCommission;
        private Long firstPremium;
    }
}