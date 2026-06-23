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
import java.time.LocalDateTime;

@Entity
@Table(name = "계약마스터_자동차상세_GA")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractMasterAutoDetail.Id.class)
public class ContractMasterAutoDetail {

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "제휴사", length = 50)
    private String partnerCompany;

    @Column(name = "갱신계약코드")
    private Integer renewalContractCode;

    @Column(name = "차량번호", length = 30)
    private String vehicleNumber;

    @Column(name = "차량명", length = 50)
    private String vehicleName;

    @Column(name = "차량종류", length = 30)
    private String vehicleType;

    @Column(name = "차량년식", length = 15)
    private String vehicleYear;

    @Column(name = "차량가액")
    private Long vehicleValue;

    @Column(name = "납입방법", length = 30)
    private String paymentMethod;

    @Column(name = "납입회차", length = 30)
    private String paymentInstallment;

    @Column(name = "초회보험료")
    private Long firstPremium;

    @Column(name = "차회보험료")
    private Long nextPremium;

    @Column(name = "차회분납일", columnDefinition = "char(8)")
    private String nextInstallmentDate;

    @Column(name = "납입최고일", columnDefinition = "char(8)")
    private String paymentMaxDate;

    @Column(name = "보종1", length = 30)
    private String insuranceType1;

    @Column(name = "보종2", length = 30)
    private String insuranceType2;

    @Column(name = "차량용도", length = 30)
    private String vehicleUsage;

    @Column(name = "계약경로", length = 30)
    private String contractRoute;

    @Column(name = "특약1", length = 30)
    private String specialClause1;

    @Column(name = "특약2", length = 30)
    private String specialClause2;

    @Column(name = "등급", length = 30)
    private String grade;

    @Column(name = "대인1")
    private Long personalInjury1;

    @Column(name = "대인2", length = 50)
    private String personalInjury2;

    @Column(name = "대인2금액")
    private Long personalInjury2Amount;

    @Column(name = "대물", length = 50)
    private String propertyDamage;

    @Column(name = "대물금액")
    private Long propertyDamageAmount;

    @Column(name = "자손", length = 50)
    private String ownInjury;

    @Column(name = "자손금액")
    private Long ownInjuryAmount;

    @Column(name = "무보", length = 50)
    private String uninsured;

    @Column(name = "무보금액")
    private Long uninsuredAmount;

    @Column(name = "자차", length = 50)
    private String ownVehicle;

    @Column(name = "자차금액")
    private Long ownVehicleAmount;

    @Column(name = "배기량", length = 50)
    private String displacement;

    @Column(name = "최초등록일", length = 50)
    private String firstRegistrationDate;

    @Column(name = "검사일자", length = 50)
    private String inspectionDate;

    @Column(name = "부속품명", length = 100)
    private String accessoryName;

    @Column(name = "부품가격")
    private Long partPrice;

    @Column(name = "차량대체", length = 50)
    private String vehicleReplacement;

    @Column(name = "비고", length = 500)
    private String remarks;

    @Column(name = "등록자", length = 30)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String policyNumber;
        private String partnerCompany;
    }
}