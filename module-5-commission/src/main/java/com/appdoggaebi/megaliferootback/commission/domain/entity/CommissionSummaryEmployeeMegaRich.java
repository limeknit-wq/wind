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
@Table(name = "수수료집계_사원_메가리치")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommissionSummaryEmployeeMegaRich.Id.class)
public class CommissionSummaryEmployeeMegaRich {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 15)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 15)
    private String headquartersCode;

    @Column(name = "지사코드", length = 15)
    private String branchCode;

    @Column(name = "지점코드", length = 15)
    private String subBranchCode;

    @Column(name = "센터코드", length = 15)
    private String centerCode;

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
    private Long vatTax;

    @Column(name = "세후지급액")
    private Long afterTaxPayment;

    @Column(name = "기타지급공제세후건수")
    private Long otherPaymentDeductionAfterTaxCount;

    @Column(name = "기타지급세후")
    private Long otherPaymentAfterTax;

    @Column(name = "기타공제세후")
    private Long otherDeductionAfterTax;

    @Column(name = "지급보류액")
    private Long holdPayment;

    @Column(name = "보류지급액")
    private Long heldPayment;

    @Column(name = "실지급액")
    private Long actualPayment;

    @Column(name = "전월미환수잔액")
    private Long previousMonthUnrecoveredBalance;

    @Column(name = "당월환수금액")
    private Long currentMonthRefundAmount;

    @Column(name = "당월미환수잔액")
    private Long currentMonthUnrecoveredBalance;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String employeeCode;
        private String headquartersCode;
    }
}