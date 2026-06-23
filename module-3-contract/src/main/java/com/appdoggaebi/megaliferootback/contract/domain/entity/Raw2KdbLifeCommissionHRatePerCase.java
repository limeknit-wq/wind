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
@Table(name = "RAW2_KDB생명_수수료효율건별")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2KdbLifeCommissionHRatePerCase.Id.class)
public class Raw2KdbLifeCommissionHRatePerCase {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "계약번호", length = 50)
    private String contractNumber;

    @jakarta.persistence.Id
    @Column(name = "모집사원", length = 50)
    private String recruitEmployee;

    @jakarta.persistence.Id
    @Column(name = "수령사원", length = 50)
    private String Employee;

    @jakarta.persistence.Id
    @Column(name = "유지회차")
    private Long maintenanceInstallment;

    @jakarta.persistence.Id
    @Column(name = "환산월초성적")
    private Long conversion;

    @jakarta.persistence.Id
    @Column(name = "모집효율수수료")
    private Long RateCommission;

    @jakarta.persistence.Id
    @Column(name = "연금전환지원수수료")
    private Long Commission;

    @jakarta.persistence.Id
    @Column(name = "일시납지원수수료")
    private Long Commission2;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "모집수수료")
    private Long Commission3;

    @jakarta.persistence.Id
    @Column(name = "납입주기")
    private Long paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "전략상품지원비")
    private Long strategicProduct;

    @jakarta.persistence.Id
    @Column(name = "상품대분류", length = 50)
    private String productMajorCategory;

    @jakarta.persistence.Id
    @Column(name = "상품중분류", length = 50)
    private String productMiddleCategory;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "응당년월", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "장기유지수수료")
    private Long MaintenanceCommission;

    @jakarta.persistence.Id
    @Column(name = "보너스기준금액")
    private Long StandardAmount;

    @jakarta.persistence.Id
    @Column(name = "성과수수료")
    private Long performanceCommission;

    @jakarta.persistence.Id
    @Column(name = "보장성판매수수료")
    private Long SalesCommission;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 50)
    private String insuranceType;

    @jakarta.persistence.Id
    @Column(name = "실손의료비수수료")
    private Long Commission4;

    @jakarta.persistence.Id
    @Column(name = "유지성과보너스")
    private Long maintenancePerformanceBonus;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String contractNumber;
        private String recruitEmployee;
        private String Employee;
        private Long maintenanceInstallment;
        private Long conversion;
        private Long RateCommission;
        private Long Commission;
        private Long Commission2;
        private String contractDate;
        private Long Commission3;
        private Long paymentCycle;
        private Long strategicProduct;
        private String productMajorCategory;
        private String productMiddleCategory;
        private Long totalPremium;
        private String colUnnamed;
        private String productCode;
        private Long MaintenanceCommission;
        private Long StandardAmount;
        private Long performanceCommission;
        private Long SalesCommission;
        private String insuranceType;
        private Long Commission4;
        private Long maintenancePerformanceBonus;
    }
}