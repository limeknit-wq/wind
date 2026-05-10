package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "수수료집계_사원_메가넷")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommissionSummaryEmployeeMegaNet.Id.class)
public class CommissionSummaryEmployeeMegaNet {

    @jakarta.persistence.Id
    @Column(name = "업적일자", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 15)
    private String employeeCode;

    @Column(name = "지급일자", length = 10)
    private String paymentDate;

    @Column(name = "사원명", length = 50)
    private String employeeName;

    @Column(name = "사업단코드", length = 15)
    private String businessUnitCode;

    @Column(name = "사업단명", length = 80)
    private String businessUnitName;

    @Column(name = "본부코드", length = 15)
    private String headquartersCode;

    @Column(name = "본부명", length = 80)
    private String headquartersName;

    @Column(name = "지점코드", length = 15)
    private String subBranchCode;

    @Column(name = "지점명", length = 80)
    private String subBranchName;

    @Column(name = "센터코드", length = 15)
    private String centerCode;

    @Column(name = "센터명", length = 80)
    private String centerName;

    @Column(name = "팀코드", length = 15)
    private String teamCode;

    @Column(name = "팀명", length = 80)
    private String teamName;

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

    @Column(name = "기타지급세전")
    private Long otherPaymentPreTax;

    @Column(name = "기타지급세전물품")
    private Long otherPaymentPreTaxGoods;

    @Column(name = "기타공제세전")
    private Long otherDeductionPreTax;

    @Column(name = "세전지급액")
    private Long preTaxPayment;

    @Column(name = "소득세")
    private Long incomeTax;

    @Column(name = "주민세")
    private Long residentTax;

    @Column(name = "세후지급액")
    private Long afterTaxPayment;

    @Column(name = "기타공제세후")
    private Long otherDeductionAfterTax;

    @Column(name = "기타지급세후")
    private Long otherPaymentAfterTax;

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

    @Column(name = "모집고")
    private Long recruitmentCommission;

    @Column(name = "OV")
    private Long overrideCommission;

    @Column(name = "기타수수료")
    private Long otherCommission;

    @Column(name = "수수료총계1")
    private Long totalCommission;

    @Column(name = "당월적립액")
    private Long monthlyAccumulation;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자", length = 30)
    private String systemDate;

    @Column(name = "동기화일자")
    private LocalDateTime syncDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String employeeCode;
    }
}
