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
@Table(name = "RAW2_현대라이프_수수료환수")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HyundaiLifeCommissionRefund.Id.class)
public class Raw2HyundaiLifeCommissionRefund {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "마감년월", length = 10)
    private String closingMonth;

    @jakarta.persistence.Id
    @Column(name = "모집설계사", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "모집설계사명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "수금설계사", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "수금설계사명", length = 50)
    private String Name2;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "보종코드", length = 50)
    private String insuranceTypeCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 200)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "환산P계")
    private Long conversionP;

    @jakarta.persistence.Id
    @Column(name = "초년도환산P")
    private Long YearConversionP;

    @jakarta.persistence.Id
    @Column(name = "2차년도환산P")
    private Long col2YearConversionP;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 50)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "납기", length = 50)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 50)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "납입회차", length = 50)
    private String paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "환수발생사유", length = 500)
    private String refund;

    @jakarta.persistence.Id
    @Column(name = "신계약수수료환수")
    private Long ContractCommissionRefund;

    @jakarta.persistence.Id
    @Column(name = "성과수수료환수")
    private Long performanceCommissionRefund;

    @jakarta.persistence.Id
    @Column(name = "계약관리수수료환수")
    private Long contractManagementCommissionRefund;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 50)
    private String insuranceType;

    @jakarta.persistence.Id
    @Column(name = "최종납입년월", length = 20)
    private String colUnnamed4;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String closingMonth;
        private String colUnnamed;
        private String Name;
        private String colUnnamed2;
        private String Name2;
        private String policyNumber;
        private String insuranceTypeCode;
        private String productName;
        private Long totalPremium;
        private Long conversionP;
        private Long YearConversionP;
        private Long col2YearConversionP;
        private String paymentCycle;
        private String colUnnamed3;
        private String contractorName;
        private String contractDate;
        private String paymentInstallment;
        private String contractStatus;
        private String refund;
        private Long ContractCommissionRefund;
        private Long performanceCommissionRefund;
        private Long contractManagementCommissionRefund;
        private String insuranceType;
        private String colUnnamed4;
    }
}