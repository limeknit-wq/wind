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
@Table(name = "RAW2_미래에셋생명_효율성적건별")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2MiraeAssetLifeHRateSJPerCase.Id.class)
public class Raw2MiraeAssetLifeHRateSJPerCase {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집자코드", length = 50)
    private String recruiterCode;

    @jakarta.persistence.Id
    @Column(name = "수금자코드", length = 50)
    private String collectorCode;

    @jakarta.persistence.Id
    @Column(name = "계약자", length = 50)
    private String contractor;

    @jakarta.persistence.Id
    @Column(name = "보종코드", length = 50)
    private String insuranceTypeCode;

    @jakarta.persistence.Id
    @Column(name = "보종명", length = 200)
    private String insuranceTypeName;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "납입횟수")
    private Long colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "종납월", length = 10)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "환산성적")
    private Long conversion;

    @jakarta.persistence.Id
    @Column(name = "효율성적")
    private Long Rate;

    @jakarta.persistence.Id
    @Column(name = "상품군", length = 50)
    private String productGroup;

    @jakarta.persistence.Id
    @Column(name = "계약관리수수료")
    private Long contractManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "계약관리추가지급")
    private Long contractManagementPayment;

    @jakarta.persistence.Id
    @Column(name = "납입방법", length = 50)
    private String paymentMethod;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 50)
    private String insuranceType;

    @jakarta.persistence.Id
    @Column(name = "유지수수료13회차")
    private Long maintenanceCommission13Installment;

    @jakarta.persistence.Id
    @Column(name = "장기유지수수료")
    private Long MaintenanceCommission;

    @jakarta.persistence.Id
    @Column(name = "전략종신유지수수료")
    private Long MaintenanceCommission2;

    @jakarta.persistence.Id
    @Column(name = "부활", length = 50)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "전략변액종신유지수수료")
    private Long MaintenanceCommission3;

    @jakarta.persistence.Id
    @Column(name = "전략보장유지수수료")
    private Long MaintenanceCommission4;

    @jakarta.persistence.Id
    @Column(name = "정기유지수수료")
    private Long MaintenanceCommission5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String recruiterCode;
        private String collectorCode;
        private String contractor;
        private String insuranceTypeCode;
        private String insuranceTypeName;
        private String contractDate;
        private Long colUnnamed;
        private String colUnnamed2;
        private Long totalPremium;
        private Long conversion;
        private Long Rate;
        private String productGroup;
        private Long contractManagementCommission;
        private Long contractManagementPayment;
        private String paymentMethod;
        private String insuranceType;
        private Long maintenanceCommission13Installment;
        private Long MaintenanceCommission;
        private Long MaintenanceCommission2;
        private String colUnnamed3;
        private Long MaintenanceCommission3;
        private Long MaintenanceCommission4;
        private Long MaintenanceCommission5;
    }
}