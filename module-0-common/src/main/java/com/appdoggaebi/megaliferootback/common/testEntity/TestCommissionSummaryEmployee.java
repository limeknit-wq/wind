package com.appdoggaebi.megaliferootback.common.testEntity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 테스트용 수수료집계_사원 엔티티.
 * 원본: commission.domain.entity.CommissionSummaryEmployee
 * SP: P_수수료집계_사원_백분율방식 (DELETE+INSERT L345,L348)
 */
@Entity
@Table(name = "수수료집계_사원_TEST")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@IdClass(TestCommissionSummaryEmployee.PK.class)
public class TestCommissionSummaryEmployee {

    @Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @Id
    @Column(name = "사원코드", length = 15)
    private String employeeCode;

    @Id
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

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class PK implements Serializable {
        private String performanceMonth;
        private String employeeCode;
        private String headquartersCode;
    }
}
