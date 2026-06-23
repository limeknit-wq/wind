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
@Table(name = "Pay_지급수수료_지급OV_구수당")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayPaymentCommissionPaymentOVGSD.Id.class)
public class PayPaymentCommissionPaymentOVGSD {

    @jakarta.persistence.Id
    @Column(name = "지급년월", length = 6)
    private String payment;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "구코드", length = 10)
    private String Code;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "계약년월", length = 10)
    private String contract;

    @Column(name = "수당구분", length = 100)
    private String Category;

    @Column(name = "모집FSR", length = 20)
    private String FSR;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "계약자", length = 50)
    private String contractor;

    @Column(name = "납입방법", length = 10)
    private String paymentMethod;

    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @Column(name = "계약상태", length = 20)
    private String contractStatus;

    @Column(name = "SC")
    private Long sc;

    @Column(name = "적용율", columnDefinition = "float")
    private Double appliedRate;

    @Column(name = "OVERRIDE산출액")
    private Long oVERRIDE;

    @Column(name = "지급율", columnDefinition = "float")
    private Double paymentRate;

    @Column(name = "지급금액")
    private Long paymentAmount2;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "수정자", length = 20)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "등록자", length = 20)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String payment;
        private String employeeCode;
        private String Code;
    }
}