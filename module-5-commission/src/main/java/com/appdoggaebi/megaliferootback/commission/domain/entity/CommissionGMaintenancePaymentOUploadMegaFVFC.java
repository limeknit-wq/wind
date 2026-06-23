package com.appdoggaebi.megaliferootback.commission.domain.entity;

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
@Table(name = "수수료기유지지급액업로드_메가에프_VFC")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommissionGMaintenancePaymentOUploadMegaFVFC.Id.class)
public class CommissionGMaintenancePaymentOUploadMegaFVFC {

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Integer seq;

    @jakarta.persistence.Id
    @Column(name = "마감년월", length = 6)
    private String closingMonth;

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @Column(name = "수금사원코드", length = 15)
    private String collectionEmployeeCode;

    @Column(name = "보험사코드", length = 20)
    private String insuranceCompanyCode;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "계약자명", length = 100)
    private String contractorName;

    @Column(name = "상품종류", length = 100)
    private String productCategory;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "환산보험료")
    private Long convertedPremium;

    @Column(name = "지급회차")
    private Integer paymentInstallment;

    @Column(name = "수수료명", length = 100)
    private String commissionName;

    @Column(name = "지급수수료")
    private Long paidCommission;

    @Column(name = "장기관리자코드1", length = 15)
    private String ManagerCode1;

    @Column(name = "장기관리자코드2", length = 15)
    private String ManagerCode2;

    @Column(name = "장기관리자코드3", length = 15)
    private String ManagerCode3;

    @Column(name = "장기관리자코드4", length = 15)
    private String ManagerCode4;

    @Column(name = "장기관리자코드5", length = 15)
    private String ManagerCode5;

    @Column(name = "일반관리자코드1", length = 15)
    private String ManagerCode12;

    @Column(name = "자동차관리자코드1", length = 15)
    private String autoManagerCode1;

    @Column(name = "자동차추가관리자코드1", length = 15)
    private String autoManagerCode12;

    @Column(name = "자동차추가관리자코드2", length = 15)
    private String autoManagerCode2;

    @Column(name = "유치자코드1", length = 15)
    private String Code1;

    @Column(name = "장기관리자수수료1")
    private Long ManagerCommission1;

    @Column(name = "장기관리자수수료2")
    private Long ManagerCommission2;

    @Column(name = "장기관리자수수료3")
    private Long ManagerCommission3;

    @Column(name = "장기관리자수수료4")
    private Long ManagerCommission4;

    @Column(name = "장기관리자수수료5")
    private Long ManagerCommission5;

    @Column(name = "일반관리자수수료1")
    private Long ManagerCommission12;

    @Column(name = "자동차관리자수수료1")
    private Long autoManagerCommission1;

    @Column(name = "자동차추가관리자수수료1")
    private Long autoManagerCommission12;

    @Column(name = "자동차추가관리자수수료2")
    private Long autoManagerCommission2;

    @Column(name = "유치자수수료1")
    private Long recruiterCommission1;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Integer seq;
        private String closingMonth;
        private String headquartersCode;
    }
}