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
@Table(name = "RAW2_메리츠화재_장기_신계약")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2MeritzFireJGSContract.Id.class)
public class Raw2MeritzFireJGSContract {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "계약자", length = 100)
    private String contractor;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 200)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "영수보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "모집수당")
    private Long colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "지급율_모집", precision = 18, scale = 3)
    private BigDecimal paymentRate;

    @jakarta.persistence.Id
    @Column(name = "유지수당")
    private Long maintenance;

    @jakarta.persistence.Id
    @Column(name = "지급율_유지", precision = 18, scale = 3)
    private BigDecimal paymentRate_Maintenance;

    @jakarta.persistence.Id
    @Column(name = "저축유지수당")
    private Long maintenanceAlt;

    @jakarta.persistence.Id
    @Column(name = "지급율_저축", precision = 18, scale = 3)
    private BigDecimal paymentRate2;

    @jakarta.persistence.Id
    @Column(name = "수금수당")
    private Long colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "지급율_수금", precision = 18, scale = 3)
    private BigDecimal paymentRate3;

    @jakarta.persistence.Id
    @Column(name = "수수료분급", length = 20)
    private String commission;

    @jakarta.persistence.Id
    @Column(name = "보험기간", length = 20)
    private String insurancePeriod;

    @jakarta.persistence.Id
    @Column(name = "납입기간", length = 50)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "납입방법", length = 50)
    private String paymentMethod;

    @jakarta.persistence.Id
    @Column(name = "납입횟수")
    private Integer colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "수정보험료")
    private Long modifiedPremium;

    @jakarta.persistence.Id
    @Column(name = "신계약월납정산수정보험료")
    private Long ContractSettlementModifiedPremium;

    @jakarta.persistence.Id
    @Column(name = "성과지급율", precision = 18, scale = 3)
    private BigDecimal performancePaymentRate;

    @jakarta.persistence.Id
    @Column(name = "성과")
    private Long performance;

    @jakarta.persistence.Id
    @Column(name = "정산수정보험료")
    private Long settlementModifiedPremium;

    @jakarta.persistence.Id
    @Column(name = "정산보험료_2차년")
    private Long settlementPremium_2;

    @jakarta.persistence.Id
    @Column(name = "보험시기", length = 20)
    private String insurance;

    @jakarta.persistence.Id
    @Column(name = "영수일자", length = 20)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "최초모집인코드", length = 50)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "최초모집인", length = 50)
    private String colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "대리점설계사코드", length = 50)
    private String Code2;

    @jakarta.persistence.Id
    @Column(name = "대리점설계사", length = 50)
    private String colUnnamed6;

    @jakarta.persistence.Id
    @Column(name = "전자청약여부", length = 10)
    private String Yn;

    @jakarta.persistence.Id
    @Column(name = "출생전여부", length = 10)
    private String Yn2;

    @jakarta.persistence.Id
    @Column(name = "출생후납입회차")
    private Integer PaymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "태아보험여부", length = 10)
    private String InsuranceYn;

    @jakarta.persistence.Id
    @Column(name = "사업단", length = 50)
    private String businessUnitCode;

    @jakarta.persistence.Id
    @Column(name = "계약월도", length = 20)
    private String contract;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String contractor;
        private String productCode;
        private String productName;
        private Long Premium;
        private Long colUnnamed;
        private BigDecimal paymentRate;
        private Long maintenance;
        private BigDecimal paymentRate_Maintenance;
        private Long maintenanceAlt;
        private BigDecimal paymentRate2;
        private Long colUnnamed2;
        private BigDecimal paymentRate3;
        private String commission;
        private String insurancePeriod;
        private String colUnnamed3;
        private String paymentMethod;
        private Integer colUnnamed4;
        private Long modifiedPremium;
        private Long ContractSettlementModifiedPremium;
        private BigDecimal performancePaymentRate;
        private Long performance;
        private Long settlementModifiedPremium;
        private Long settlementPremium_2;
        private String insurance;
        private String DateValue;
        private String Code;
        private String colUnnamed5;
        private String Code2;
        private String colUnnamed6;
        private String Yn;
        private String Yn2;
        private Integer PaymentInstallment;
        private String InsuranceYn;
        private String businessUnitCode;
        private String contract;
    }
}