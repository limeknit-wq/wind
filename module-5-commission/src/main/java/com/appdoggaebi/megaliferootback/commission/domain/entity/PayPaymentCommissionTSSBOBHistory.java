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
@Table(name = "Pay_지급수수료_타생손보_일반_이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayPaymentCommissionTSSBOBHistory.Id.class)
public class PayPaymentCommissionTSSBOBHistory {

    @jakarta.persistence.Id
    @Column(name = "지급년월", length = 6)
    private String payment;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 10)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "팀코드", length = 10)
    private String teamCode;

    @jakarta.persistence.Id
    @Column(name = "지점장사원코드", length = 10)
    private String subBranchCodeEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "위촉일자", length = 8)
    private String commissionDate;

    @jakarta.persistence.Id
    @Column(name = "해촉일자", length = 8)
    private String dismissalDate;

    @jakarta.persistence.Id
    @Column(name = "해촉대상자", length = 1)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "자격정지자", length = 1)
    private String qualification;

    @jakarta.persistence.Id
    @Column(name = "활동정지자", length = 1)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "영업정지자", length = 1)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "지점장분급대상자", length = 1)
    private String subBranchCode2;

    @jakarta.persistence.Id
    @Column(name = "분급대상자", length = 1)
    private String colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "지점장갱신불가자", length = 1)
    private String subBranchCode3;

    @jakarta.persistence.Id
    @Column(name = "갱신불가자", length = 1)
    private String colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "지점장갱신거부자", length = 1)
    private String subBranchCode4;

    @jakarta.persistence.Id
    @Column(name = "갱신거부자", length = 1)
    private String colUnnamed6;

    @jakarta.persistence.Id
    @Column(name = "분급여부", length = 1)
    private String Salary;

    @jakarta.persistence.Id
    @Column(name = "지급대상자", length = 1)
    private String payment2;

    @jakarta.persistence.Id
    @Column(name = "분할지급건대상자", length = 1)
    private String paymentAlt;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "수수료코드", length = 10)
    private String commissionCode;

    @jakarta.persistence.Id
    @Column(name = "수수료명", length = 50)
    private String commissionName;

    @jakarta.persistence.Id
    @Column(name = "보험사구분", length = 1)
    private String insuranceCompanyType;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "계약이관구분", length = 10)
    private String contractTransferType;

    @jakarta.persistence.Id
    @Column(name = "분급지급여부", length = 1)
    private String PaymentYn;

    @jakarta.persistence.Id
    @Column(name = "계약존재여부", length = 1)
    private String contractYn;

    @jakarta.persistence.Id
    @Column(name = "신계약정지여부", length = 1)
    private String contractYnAlt;

    @jakarta.persistence.Id
    @Column(name = "MPOVR여부", length = 1)
    private String mPOVRYn;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "총지급회차")
    private Integer totalPaymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "분급회차")
    private Integer Installment;

    @jakarta.persistence.Id
    @Column(name = "공유율", columnDefinition = "float")
    private Double shareRate;

    @jakarta.persistence.Id
    @Column(name = "원본_보험사지급액", columnDefinition = "float")
    private Double insuranceCompanyPaymentAmountAlt;

    @jakarta.persistence.Id
    @Column(name = "원본_FP기준금액", columnDefinition = "float")
    private Double fPStandardAmountAlt;

    @jakarta.persistence.Id
    @Column(name = "원본_실지급액", columnDefinition = "float")
    private Double actualPaymentAlt;

    @jakarta.persistence.Id
    @Column(name = "보험사지급액", columnDefinition = "float")
    private Double insuranceCompanyPaymentAmount;

    @jakarta.persistence.Id
    @Column(name = "FP기준금액", columnDefinition = "float")
    private Double fPStandardAmount;

    @jakarta.persistence.Id
    @Column(name = "실지급액", columnDefinition = "float")
    private Double actualPayment;

    @jakarta.persistence.Id
    @Column(name = "지급액", columnDefinition = "float")
    private Double paymentAmount;

    @jakarta.persistence.Id
    @Column(name = "적립액", columnDefinition = "float")
    private Double accumulation;

    @jakarta.persistence.Id
    @Column(name = "전체_수수료합계", columnDefinition = "float")
    private Double CommissionTotal;

    @jakarta.persistence.Id
    @Column(name = "전체_FP기준금액", columnDefinition = "float")
    private Double FPStandardAmount2;

    @jakarta.persistence.Id
    @Column(name = "전체_FP금액", columnDefinition = "float")
    private Double FPAmount;

    @jakarta.persistence.Id
    @Column(name = "증번ID")
    private Long policyNumberID;

    @jakarta.persistence.Id
    @Column(name = "MPOVR지급액", columnDefinition = "float")
    private Double mPOVRPaymentAmount;

    @jakarta.persistence.Id
    @Column(name = "MPOVR적립액", columnDefinition = "float")
    private Double mPOVRAccumulation;

    @jakarta.persistence.Id
    @Column(name = "MPOVR기준금액", columnDefinition = "float")
    private Double mPOVRStandardAmount;

    @jakarta.persistence.Id
    @Column(name = "MPOVR기준지급액", columnDefinition = "float")
    private Double mPOVRStandardPaymentAmount;

    @jakarta.persistence.Id
    @Column(name = "MPOVR기준지급율", columnDefinition = "float")
    private Double mPOVRStandardPaymentRate;

    @jakarta.persistence.Id
    @Column(name = "MPOVR지급율", columnDefinition = "float")
    private Double mPOVRPaymentRate;

    @jakarta.persistence.Id
    @Column(name = "MPOVR적립율", columnDefinition = "float")
    private Double mPOVRAccumulationRate;

    @jakarta.persistence.Id
    @Column(name = "등록자", length = 20)
    private String registrar;

    @jakarta.persistence.Id
    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String payment;
        private String insuranceCompanyCode;
        private String employeeCode;
        private String storeCode;
        private String subBranchCode;
        private String teamCode;
        private String subBranchCodeEmployeeCode;
        private String commissionDate;
        private String dismissalDate;
        private String colUnnamed;
        private String qualification;
        private String colUnnamed2;
        private String colUnnamed3;
        private String subBranchCode2;
        private String colUnnamed4;
        private String subBranchCode3;
        private String colUnnamed5;
        private String subBranchCode4;
        private String colUnnamed6;
        private String Salary;
        private String payment2;
        private String paymentAlt;
        private String policyNumber;
        private String commissionCode;
        private String commissionName;
        private String insuranceCompanyType;
        private String contractDate;
        private String contractTransferType;
        private String PaymentYn;
        private String contractYn;
        private String contractYnAlt;
        private String mPOVRYn;
        private Integer paymentInstallment;
        private Integer totalPaymentInstallment;
        private Integer Installment;
        private Double shareRate;
        private Double insuranceCompanyPaymentAmountAlt;
        private Double fPStandardAmountAlt;
        private Double actualPaymentAlt;
        private Double insuranceCompanyPaymentAmount;
        private Double fPStandardAmount;
        private Double actualPayment;
        private Double paymentAmount;
        private Double accumulation;
        private Double CommissionTotal;
        private Double FPStandardAmount2;
        private Double FPAmount;
        private Long policyNumberID;
        private Double mPOVRPaymentAmount;
        private Double mPOVRAccumulation;
        private Double mPOVRStandardAmount;
        private Double mPOVRStandardPaymentAmount;
        private Double mPOVRStandardPaymentRate;
        private Double mPOVRPaymentRate;
        private Double mPOVRAccumulationRate;
        private String registrar;
        private LocalDateTime registerDate;
    }
}