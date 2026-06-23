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
@Table(name = "RAW2_ABL생명_장기유지")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2AblLifeJGMaintenance.Id.class)
public class Raw2AblLifeJGMaintenance {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "대리점코드", length = 30)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "대리점명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "모집지점코드", length = 30)
    private String SubBranchCode;

    @jakarta.persistence.Id
    @Column(name = "모집지점명", length = 50)
    private String SubBranchName;

    @jakarta.persistence.Id
    @Column(name = "모집사원코드", length = 50)
    private String recruitEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "모집사원명", length = 50)
    private String recruitEmployeeName;

    @jakarta.persistence.Id
    @Column(name = "수금지점코드", length = 50)
    private String collectionSubBranchCode;

    @jakarta.persistence.Id
    @Column(name = "수금지점명", length = 50)
    private String SubBranchName2;

    @jakarta.persistence.Id
    @Column(name = "수금사원코드", length = 50)
    private String collectionEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "수금사원명", length = 50)
    private String collectionEmployeeName;

    @jakarta.persistence.Id
    @Column(name = "증번", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 20)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "주보종코드", length = 30)
    private String InsuranceTypeCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "납입유형", length = 30)
    private String Type;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Long installment;

    @jakarta.persistence.Id
    @Column(name = "선지급유형", length = 30)
    private String advancePaymentType;

    @jakarta.persistence.Id
    @Column(name = "선지급유형_보장성", length = 30)
    private String advancePaymentType2;

    @jakarta.persistence.Id
    @Column(name = "환수사유", length = 50)
    private String refund;

    @jakarta.persistence.Id
    @Column(name = "환수시기준회차")
    private Long refundStandardInstallment;

    @jakarta.persistence.Id
    @Column(name = "상품분류", length = 30)
    private String productClassification;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 30)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "GA장기유지수수료_보험료")
    private Long gAMaintenanceCommission_Premium;

    @jakarta.persistence.Id
    @Column(name = "GA장기유지수수료_지급율", precision = 10, scale = 3)
    private BigDecimal gAMaintenanceCommission_PaymentRate;

    @jakarta.persistence.Id
    @Column(name = "GA장기유지수수료_지급액")
    private Long gAMaintenanceCommission_PaymentAmount;

    @jakarta.persistence.Id
    @Column(name = "사업단", length = 50)
    private String businessUnitCode;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String Code;
        private String Name;
        private String SubBranchCode;
        private String SubBranchName;
        private String recruitEmployeeCode;
        private String recruitEmployeeName;
        private String collectionSubBranchCode;
        private String SubBranchName2;
        private String collectionEmployeeCode;
        private String collectionEmployeeName;
        private String policyNumber;
        private String contractorName;
        private String contractDate;
        private String InsuranceTypeCode;
        private String productName;
        private Long totalPremium;
        private String Type;
        private Long installment;
        private String advancePaymentType;
        private String advancePaymentType2;
        private String refund;
        private Long refundStandardInstallment;
        private String productClassification;
        private String productCode;
        private Long gAMaintenanceCommission_Premium;
        private BigDecimal gAMaintenanceCommission_PaymentRate;
        private Long gAMaintenanceCommission_PaymentAmount;
        private String businessUnitCode;
    }
}