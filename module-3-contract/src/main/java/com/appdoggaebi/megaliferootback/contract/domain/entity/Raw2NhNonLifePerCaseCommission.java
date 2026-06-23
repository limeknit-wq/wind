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
@Table(name = "RAW2_농협손보_건별수수료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2NhNonLifePerCaseCommission.Id.class)
public class Raw2NhNonLifePerCaseCommission {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "계약일", length = 10)
    private String contract;

    @jakarta.persistence.Id
    @Column(name = "납입일", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Long paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "보험료")
    private Long premium;

    @jakarta.persistence.Id
    @Column(name = "신계약CPC")
    private Long ContractCPC;

    @jakarta.persistence.Id
    @Column(name = "입금CPC")
    private Long CPC;

    @jakarta.persistence.Id
    @Column(name = "변경CPC")
    private Long changeCPC;

    @jakarta.persistence.Id
    @Column(name = "정산CPC")
    private Long settlementCPC;

    @jakarta.persistence.Id
    @Column(name = "모집수수료")
    private Long Commission;

    @jakarta.persistence.Id
    @Column(name = "유지수수료")
    private Long maintenanceCommission;

    @jakarta.persistence.Id
    @Column(name = "선지급수수료")
    private Long advancePaymentCommission;

    @jakarta.persistence.Id
    @Column(name = "계약관리수수료")
    private Long contractManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "수금수수료")
    private Long collectionCommission;

    @jakarta.persistence.Id
    @Column(name = "계약구분", length = 50)
    private String contractType;

    @jakarta.persistence.Id
    @Column(name = "그룹코드", length = 50)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "취급자코드", length = 50)
    private String Code2;

    @jakarta.persistence.Id
    @Column(name = "사용인코드", length = 50)
    private String agentCode;

    @jakarta.persistence.Id
    @Column(name = "환산실적", length = 50)
    private String conversionPerformance2;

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
        private String productName;
        private String contractorName;
        private String contract;
        private String colUnnamed;
        private String contractStatus;
        private Long paymentInstallment;
        private Long premium;
        private Long ContractCPC;
        private Long CPC;
        private Long changeCPC;
        private Long settlementCPC;
        private Long Commission;
        private Long maintenanceCommission;
        private Long advancePaymentCommission;
        private Long contractManagementCommission;
        private Long collectionCommission;
        private String contractType;
        private String Code;
        private String Code2;
        private String agentCode;
        private String conversionPerformance2;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}