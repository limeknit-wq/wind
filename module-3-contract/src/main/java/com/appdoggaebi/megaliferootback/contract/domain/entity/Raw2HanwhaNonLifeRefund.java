package com.appdoggaebi.megaliferootback.contract.domain.entity;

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
import java.math.BigDecimal;

@Entity
@Table(name = "RAW2_한화손보_환수")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HanwhaNonLifeRefund.Id.class)
public class Raw2HanwhaNonLifeRefund {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "사용인번호", length = 50)
    private String agentNumber;

    @jakarta.persistence.Id
    @Column(name = "환수금액")
    private Long refundAmount;

    @jakarta.persistence.Id
    @Column(name = "환수사유명", length = 50)
    private String refundName;

    @jakarta.persistence.Id
    @Column(name = "보험시기", length = 50)
    private String insurance;

    @jakarta.persistence.Id
    @Column(name = "납입횟수", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "납입주기코드", length = 50)
    private String paymentCycleCode;

    @jakarta.persistence.Id
    @Column(name = "영수보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "최종환산")
    private Long Conversion;

    @jakarta.persistence.Id
    @Column(name = "환수마감년월", length = 50)
    private String refundClosingMonth;

    @jakarta.persistence.Id
    @Column(name = "보험종목명", length = 50)
    private String insuranceName;

    @jakarta.persistence.Id
    @Column(name = "장기신계약환산실적")
    private Long ContractConversionPerformance2;

    @jakarta.persistence.Id
    @Column(name = "기지급수당금액")
    private Long PaymentAllowanceAmount;

    @jakarta.persistence.Id
    @Column(name = "환수율", precision = 7, scale = 3)
    private BigDecimal refundRate;

    @jakarta.persistence.Id
    @Column(name = "임시1", length = 50)
    private String temp1;

    @jakarta.persistence.Id
    @Column(name = "임시2", length = 50)
    private String temp2;

    @jakarta.persistence.Id
    @Column(name = "임시3", length = 50)
    private String temp3;

    @jakarta.persistence.Id
    @Column(name = "임시4", length = 50)
    private String temp4;

    @jakarta.persistence.Id
    @Column(name = "임시5", length = 50)
    private String temp5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String agentNumber;
        private Long refundAmount;
        private String refundName;
        private String insurance;
        private String colUnnamed;
        private String paymentCycleCode;
        private Long Premium;
        private Long Conversion;
        private String refundClosingMonth;
        private String insuranceName;
        private Long ContractConversionPerformance2;
        private Long PaymentAllowanceAmount;
        private BigDecimal refundRate;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}