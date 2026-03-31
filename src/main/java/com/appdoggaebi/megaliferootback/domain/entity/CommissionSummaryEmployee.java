package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "수수료집계_사원")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommissionSummaryEmployee.Id.class)
public class CommissionSummaryEmployee {

    @jakarta.persistence.Id
    @Column(name = "지급일자", length = 10)
    private String paymentDate;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 9)
    private String employeeCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "사원코드", insertable = false, updatable = false)
    private Employee employee;

    @Column(name = "본부코드", length = 7)
    private String headquartersCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "본부코드", insertable = false, updatable = false)
    private Headquarters headquarters;

    @Column(name = "지사코드", length = 7)
    private String branchCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "지사코드", insertable = false, updatable = false)
    private Branch branch;

    @Column(name = "지점코드", length = 7)
    private String subBranchCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "지점코드", insertable = false, updatable = false)
    private SubBranch subBranch;

    @Column(name = "팀코드", length = 15)
    private String teamCode;

    @Column(name = "지급구분", length = 20)
    private String paymentType;

    @Column(name = "신계약건수")
    private Integer newContractCount;

    @Column(name = "신계약보험료")
    private Long newContractPremium;

    @Column(name = "유지계약건수")
    private Integer maintenanceContractCount;

    @Column(name = "유지계약보험료")
    private Long maintenanceContractPremium;

    @Column(name = "해약건수")
    private Integer cancellationCount;

    @Column(name = "지급수수료")
    private Long paidCommission;

    @Column(name = "환수수수료")
    private Long refundCommission;

    @Column(name = "기타지급공제세전건수")
    private Long otherPaymentDeductionPreTaxCount;

    @Column(name = "기타지급세전")
    private Long otherPaymentPreTax;

    @Column(name = "기타공제세전")
    private Long otherDeductionPreTax;

    @Column(name = "기타지급세전물품")
    private Long otherPaymentPreTaxGoods;

    @Column(name = "세전지급액")
    private Long preTaxPayment;

    @Column(name = "소득세")
    private Long incomeTax;

    @Column(name = "주민세")
    private Long residentTax;

    @Column(name = "부가세")
    private Long vat;

    @Column(name = "세후지급액")
    private Long postTaxPayment;

    @Column(name = "기타지급공제세후건수")
    private Long otherPaymentDeductionPostTaxCount;

    @Column(name = "기타지급세후")
    private Long otherPaymentPostTax;

    @Column(name = "기타공제세후")
    private Long otherDeductionPostTax;

    @Column(name = "지급보류액")
    private Long holdPayment;

    @Column(name = "보류지급액")
    private Long holdReleasedPayment;

    @Column(name = "실지급액")
    private Long actualPayment;

    @Column(name = "전월미환수잔액")
    private Long previousMonthUnrecoveredBalance;

    @Column(name = "당월환수금액")
    private Long currentMonthRecoveryAmount;

    @Column(name = "당월미환수잔액")
    private Long currentMonthUnrecoveredBalance;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String paymentDate;
        private String employeeCode;
    }
}
