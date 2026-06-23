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
@Table(name = "Pay_수입수수료_수수료항목")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PaySOCommissionCommissionItem.Id.class)
public class PaySOCommissionCommissionItem {

    @jakarta.persistence.Id
    @Column(name = "지급년월", length = 8)
    private String payment;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "수수료코드", length = 50)
    private String commissionCode;

    @Column(name = "수수료명", length = 100)
    private String commissionName;

    @Column(name = "지급구분", length = 50)
    private String paymentType;

    @Column(name = "보험사지급액", columnDefinition = "float")
    private Double insuranceCompanyPaymentAmount;

    @Column(name = "실지급액", columnDefinition = "float")
    private Double actualPayment;

    @Column(name = "FP기준금액", columnDefinition = "float")
    private Double fPStandardAmount;

    @Column(name = "공유율", columnDefinition = "float")
    private Double shareRate;

    @Column(name = "증번ID")
    private Long policyNumberID;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "등록자", length = 10)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정자", length = 10)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String payment;
        private String insuranceCompanyCode;
        private String policyNumber;
    }
}