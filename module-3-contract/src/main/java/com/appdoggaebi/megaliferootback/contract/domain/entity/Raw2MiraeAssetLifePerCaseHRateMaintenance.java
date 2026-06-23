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
@Table(name = "RAW2_미래에셋생명_건별효율유지")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2MiraeAssetLifePerCaseHRateMaintenance.Id.class)
public class Raw2MiraeAssetLifePerCaseHRateMaintenance {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "수금권역코드", length = 10)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "수금사업부코드", length = 10)
    private String BusinessCode;

    @jakarta.persistence.Id
    @Column(name = "수금지점코드", length = 10)
    private String collectionSubBranchCode;

    @jakarta.persistence.Id
    @Column(name = "수금영업소코드", length = 10)
    private String Code2;

    @jakarta.persistence.Id
    @Column(name = "수금영업소명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "상태", length = 10)
    private String status;

    @jakarta.persistence.Id
    @Column(name = "모집현소속", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "수금현소속", length = 10)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "조건", length = 10)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "GA상태", length = 10)
    private String gAStatus;

    @jakarta.persistence.Id
    @Column(name = "증서번호", length = 50)
    private String Number;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "신계약계약일자", length = 10)
    private String ContractContractDate;

    @jakarta.persistence.Id
    @Column(name = "계약월", length = 10)
    private String contract;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 10)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "납기", length = 10)
    private String colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "납입횟수")
    private Integer colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "환산성적")
    private Long conversion;

    @jakarta.persistence.Id
    @Column(name = "선지급배수")
    private Integer advancePayment;

    @jakarta.persistence.Id
    @Column(name = "계약관리상품군", length = 10)
    private String contractManagementProductGroup;

    @jakarta.persistence.Id
    @Column(name = "분급회차")
    private Integer Installment;

    @jakarta.persistence.Id
    @Column(name = "계약관리수수료")
    private Long contractManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "계약유지수수료")
    private Long contractMaintenanceCommission;

    @jakarta.persistence.Id
    @Column(name = "월지급계약유지수수료")
    private Long PaymentContractMaintenanceCommission;

    @jakarta.persistence.Id
    @Column(name = "보종코드", length = 10)
    private String insuranceTypeCode;

    @jakarta.persistence.Id
    @Column(name = "상품군", length = 50)
    private String productGroup;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "전략종신유지수수료")
    private Long MaintenanceCommission;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String Code;
        private String BusinessCode;
        private String collectionSubBranchCode;
        private String Code2;
        private String Name;
        private String status;
        private String colUnnamed;
        private String colUnnamed2;
        private String colUnnamed3;
        private String gAStatus;
        private String Number;
        private String contractDate;
        private String ContractContractDate;
        private String contract;
        private String paymentCycle;
        private String colUnnamed4;
        private Integer colUnnamed5;
        private Long conversion;
        private Integer advancePayment;
        private String contractManagementProductGroup;
        private Integer Installment;
        private Long contractManagementCommission;
        private Long contractMaintenanceCommission;
        private Long PaymentContractMaintenanceCommission;
        private String insuranceTypeCode;
        private String productGroup;
        private String productName;
        private Long MaintenanceCommission;
    }
}