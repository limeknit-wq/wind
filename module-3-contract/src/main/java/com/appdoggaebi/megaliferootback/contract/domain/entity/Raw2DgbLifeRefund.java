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
@Table(name = "RAW2_DGB생명_환수")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2DgbLifeRefund.Id.class)
public class Raw2DgbLifeRefund {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집설계사", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "수금설계사", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "납입주기")
    private Integer paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "납입주기명", length = 50)
    private String paymentCycleName;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "최초환산성적")
    private Long Conversion;

    @jakarta.persistence.Id
    @Column(name = "환수환산성적")
    private Long refundConversion;

    @jakarta.persistence.Id
    @Column(name = "최종납입회차")
    private Integer lastPaymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 50)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "최종납입년월", length = 10)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "모집수수료")
    private Long Commission;

    @jakarta.persistence.Id
    @Column(name = "계약관리수수료")
    private Long contractManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "보장성보험수수료")
    private Long InsuranceCommission;

    @jakarta.persistence.Id
    @Column(name = "일시납수수료")
    private Long Commission2;

    @jakarta.persistence.Id
    @Column(name = "보장성보험유지수수료")
    private Long InsuranceMaintenanceCommission;

    @jakarta.persistence.Id
    @Column(name = "저축성장기유지수수환수")
    private Long MaintenanceRefund;

    @jakarta.persistence.Id
    @Column(name = "모집수수료미유지환수")
    private Long CommissionMaintenanceRefund;

    @jakarta.persistence.Id
    @Column(name = "간접비환수")
    private Long Refund;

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
        private String policyNumber;
        private String colUnnamed;
        private String colUnnamed2;
        private String contractStatus;
        private Integer paymentCycle;
        private String paymentCycleName;
        private Long totalPremium;
        private Long Conversion;
        private Long refundConversion;
        private Integer lastPaymentInstallment;
        private String contractDate;
        private String contractorName;
        private String productName;
        private String colUnnamed3;
        private Long Commission;
        private Long contractManagementCommission;
        private Long InsuranceCommission;
        private Long Commission2;
        private Long InsuranceMaintenanceCommission;
        private Long MaintenanceRefund;
        private Long CommissionMaintenanceRefund;
        private Long Refund;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}