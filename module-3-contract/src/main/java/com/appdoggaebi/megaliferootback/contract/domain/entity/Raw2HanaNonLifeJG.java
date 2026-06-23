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
@Table(name = "RAW2_하나손보_장기")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HanaNonLifeJG.Id.class)
public class Raw2HanaNonLifeJG {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "보험시기", length = 10)
    private String insurance;

    @jakarta.persistence.Id
    @Column(name = "영수일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "수금방법", length = 50)
    private String collectionMethod;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "소속코드", length = 50)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "소속", length = 100)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "취급자코드", length = 50)
    private String Code2;

    @jakarta.persistence.Id
    @Column(name = "취급자", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "대리점설계사코드", length = 50)
    private String Code3;

    @jakarta.persistence.Id
    @Column(name = "대리점설계사명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 200)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "계약자번호", length = 50)
    private String contractorNumber;

    @jakarta.persistence.Id
    @Column(name = "계약자", length = 50)
    private String contractor;

    @jakarta.persistence.Id
    @Column(name = "보험기간", length = 10)
    private String insurancePeriod;

    @jakarta.persistence.Id
    @Column(name = "납입기간", length = 10)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 20)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "미유지회차")
    private Integer MaintenanceInstallment;

    @jakarta.persistence.Id
    @Column(name = "월납환산보험료")
    private Long ConvertedPremium;

    @jakarta.persistence.Id
    @Column(name = "수정보험료")
    private Long modifiedPremium;

    @jakarta.persistence.Id
    @Column(name = "영수보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "신계약수수료")
    private Long ContractCommission;

    @jakarta.persistence.Id
    @Column(name = "유지수수료")
    private Long maintenanceCommission;

    @jakarta.persistence.Id
    @Column(name = "수금수수료")
    private Long collectionCommission;

    @jakarta.persistence.Id
    @Column(name = "계약관리수수료")
    private Long contractManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "환수수수료")
    private Long refundCommission;

    @jakarta.persistence.Id
    @Column(name = "수수료합계")
    private Long commissionTotal;

    @jakarta.persistence.Id
    @Column(name = "신계약지급률")
    private Integer ContractPayment;

    @jakarta.persistence.Id
    @Column(name = "유지지급률", precision = 8, scale = 3)
    private BigDecimal maintenancePayment;

    @jakarta.persistence.Id
    @Column(name = "수금지급률", precision = 8, scale = 3)
    private BigDecimal Payment;

    @jakarta.persistence.Id
    @Column(name = "계약관리지급률", precision = 8, scale = 3)
    private BigDecimal contractManagementPayment;

    @jakarta.persistence.Id
    @Column(name = "환수율", precision = 8, scale = 3)
    private BigDecimal refundRate;

    @jakarta.persistence.Id
    @Column(name = "최초취급자코드", length = 50)
    private String Code4;

    @jakarta.persistence.Id
    @Column(name = "최초취급자", length = 50)
    private String colUnnamed4;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String insurance;
        private String DateValue;
        private String collectionMethod;
        private String contractStatus;
        private String Code;
        private String colUnnamed;
        private String Code2;
        private String colUnnamed2;
        private String Code3;
        private String Name;
        private String productCode;
        private String productName;
        private String contractorNumber;
        private String contractor;
        private String insurancePeriod;
        private String colUnnamed3;
        private String paymentCycle;
        private Integer paymentInstallment;
        private Integer MaintenanceInstallment;
        private Long ConvertedPremium;
        private Long modifiedPremium;
        private Long Premium;
        private Long ContractCommission;
        private Long maintenanceCommission;
        private Long collectionCommission;
        private Long contractManagementCommission;
        private Long refundCommission;
        private Long commissionTotal;
        private Integer ContractPayment;
        private BigDecimal maintenancePayment;
        private BigDecimal Payment;
        private BigDecimal contractManagementPayment;
        private BigDecimal refundRate;
        private String Code4;
        private String colUnnamed4;
    }
}