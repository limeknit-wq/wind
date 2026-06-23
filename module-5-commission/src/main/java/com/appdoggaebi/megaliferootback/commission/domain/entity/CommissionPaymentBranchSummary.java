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
@Table(name = "수수료지급_지사집계")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommissionPaymentBranchSummary.Id.class)
public class CommissionPaymentBranchSummary {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 15)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 10)
    private String category;

    @Column(name = "원장수수료")
    private Long Commission;

    @Column(name = "지급수수료")
    private Long paidCommission;

    @Column(name = "분담금")
    private Long colUnnamed;

    @Column(name = "미수환입")
    private Long colUnnamed2;

    @Column(name = "세전누적미수금")
    private Long colUnnamed3;

    @Column(name = "세전경비")
    private Long colUnnamed4;

    @Column(name = "기타지급공제")
    private Long etcPaymentDeduction;

    @Column(name = "지사수당합계")
    private Long branchCodeTotal;

    @Column(name = "지사장유사수당")
    private Long branchManager;

    @Column(name = "지사장현금시책")
    private Long branchManager2;

    @Column(name = "과표")
    private Long colUnnamed5;

    @Column(name = "소득세")
    private Long incomeTax;

    @Column(name = "주민세")
    private Long residentTax;

    @Column(name = "세후경비")
    private Long colUnnamed6;

    @Column(name = "기지급액")
    private Long PaymentAmount;

    @Column(name = "세후지급액")
    private Long afterTaxPayment;

    @Column(name = "사원공제")
    private Long employeeDeduction;

    @Column(name = "세후전월정산")
    private Long PreviousMonthSettlement;

    @Column(name = "선지급액")
    private Long advancePayment;

    @Column(name = "적립금액")
    private Long accumulationAmount;

    @Column(name = "입금액")
    private Long Amount;

    @Column(name = "실지급액")
    private Long actualPayment;

    @Column(name = "본사마감", length = 1)
    private String Closing;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String employeeCode;
        private String category;
    }
}