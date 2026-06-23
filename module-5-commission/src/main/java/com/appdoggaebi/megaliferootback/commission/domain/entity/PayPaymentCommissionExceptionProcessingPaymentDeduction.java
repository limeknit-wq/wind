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
@Table(name = "Pay_지급수수료_예외처리_지급공제")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayPaymentCommissionExceptionProcessingPaymentDeduction.Id.class)
public class PayPaymentCommissionExceptionProcessingPaymentDeduction {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "지급년월", length = 6)
    private String payment;

    @jakarta.persistence.Id
    @Column(name = "구분코드", length = 10)
    private String categoryCode;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "구분명", length = 50)
    private String categoryName;

    @Column(name = "과표여부", length = 1)
    private String taxBaseYn;

    @Column(name = "기지급공제여부", length = 1)
    private String previousPaymentDeductionYn;

    @Column(name = "원천세공제여부", length = 1)
    private String withholdingTaxDeductionYn;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "항목코드")
    private Integer itemCode;

    @Column(name = "지급공제항목", length = 200)
    private String paymentDeductionItem;

    @Column(name = "지급공제액")
    private Long paymentDeductionAmount;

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
        private Long serialNumber;
        private String payment;
        private String categoryCode;
        private String employeeCode;
    }
}