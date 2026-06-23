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
@Table(name = "Pay_지급수수료_증권번호별항목")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayPaymentCommissionPolicyNumber2ByItem.Id.class)
public class PayPaymentCommissionPolicyNumber2ByItem {

    @jakarta.persistence.Id
    @Column(name = "지급년월", length = 6)
    private String payment;

    @jakarta.persistence.Id
    @Column(name = "수수료코드", length = 10)
    private String commissionCode;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "수수료명", length = 50)
    private String commissionName;

    @Column(name = "지급액", columnDefinition = "float")
    private Double paymentAmount;

    @Column(name = "지급율", columnDefinition = "float")
    private Double paymentRate;

    @Column(name = "유지지급율", columnDefinition = "float")
    private Double maintenancePaymentRate;

    @Column(name = "쉐어율")
    private Long Rate;

    @Column(name = "쉐어ID", columnDefinition = "float")
    private Double ID;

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
        private String commissionCode;
        private String employeeCode;
    }
}