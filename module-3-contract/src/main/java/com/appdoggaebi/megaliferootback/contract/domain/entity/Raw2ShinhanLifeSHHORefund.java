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
@Table(name = "RAW2_신한생명_실효해약환수")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2ShinhanLifeSHHORefund.Id.class)
public class Raw2ShinhanLifeSHHORefund {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "마감년월", length = 50)
    private String closingMonth;

    @jakarta.persistence.Id
    @Column(name = "보험계약번호", length = 50)
    private String insuranceContractNumber;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Long paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "최종월", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 50)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 50)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "법인명", length = 100)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "모집자인사번호", length = 50)
    private String recruiterNumber;

    @jakarta.persistence.Id
    @Column(name = "모집자인사조직분류코드", length = 50)
    private String recruiterOrganizationClassificationCode;

    @jakarta.persistence.Id
    @Column(name = "전월13회통산유지율", precision = 18, scale = 3)
    private BigDecimal previousMonth13MaintenanceRate;

    @jakarta.persistence.Id
    @Column(name = "환산보험료1차년도")
    private Long convertedPremium1Year;

    @jakarta.persistence.Id
    @Column(name = "미유지회차별환수율", precision = 18, scale = 3)
    private BigDecimal MaintenanceInstallmentByRefundRate;

    @jakarta.persistence.Id
    @Column(name = "환수환산P", precision = 18, scale = 3)
    private BigDecimal refundConversionP;

    @jakarta.persistence.Id
    @Column(name = "수수료지급율_관리수수료")
    private Long commissionPaymentRate_ManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "수수료지급율_사무추진비")
    private Long commissionPaymentRate;

    @jakarta.persistence.Id
    @Column(name = "수수료지급율_성과수수료")
    private Long commissionPaymentRate_PerformanceCommission;

    @jakarta.persistence.Id
    @Column(name = "수수료지급율_육성수수료")
    private Long commissionPaymentRate_Commission;

    @jakarta.persistence.Id
    @Column(name = "지급율합")
    private Long paymentRate;

    @jakarta.persistence.Id
    @Column(name = "환수금액")
    private Long refundAmount;

    @jakarta.persistence.Id
    @Column(name = "임시1", length = 50)
    private String temp1;

    @jakarta.persistence.Id
    @Column(name = "임시2", length = 50)
    private String temp2;

    @jakarta.persistence.Id
    @Column(name = "임시3", length = 50)
    private String temp3;

    @jakarta.persistence.Id
    @Column(name = "임시4", length = 50)
    private String temp4;

    @jakarta.persistence.Id
    @Column(name = "임시5", length = 50)
    private String temp5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String closingMonth;
        private String insuranceContractNumber;
        private Long paymentInstallment;
        private String colUnnamed;
        private String contractDate;
        private String subBranchCode;
        private String Name;
        private String recruiterNumber;
        private String recruiterOrganizationClassificationCode;
        private BigDecimal previousMonth13MaintenanceRate;
        private Long convertedPremium1Year;
        private BigDecimal MaintenanceInstallmentByRefundRate;
        private BigDecimal refundConversionP;
        private Long commissionPaymentRate_ManagementCommission;
        private Long commissionPaymentRate;
        private Long commissionPaymentRate_PerformanceCommission;
        private Long commissionPaymentRate_Commission;
        private Long paymentRate;
        private Long refundAmount;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}