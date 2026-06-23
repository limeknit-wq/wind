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
@Table(name = "RAW2_하나손보_일반")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HanaNonLifeOB.Id.class)
public class Raw2HanaNonLifeOB {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "보험시기", length = 10)
    private String insurance;

    @jakarta.persistence.Id
    @Column(name = "영수일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "취급자코드", length = 50)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "취급자", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "대리점설계사코드", length = 50)
    private String Code2;

    @jakarta.persistence.Id
    @Column(name = "대리점설계사명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 200)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 20)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "영수보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "특약임의구분", length = 20)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "출재수수료율", precision = 18, scale = 3)
    private BigDecimal CommissionRate;

    @jakarta.persistence.Id
    @Column(name = "비례지급금액")
    private Long PaymentAmount2;

    @jakarta.persistence.Id
    @Column(name = "비례지급율", precision = 18, scale = 3)
    private BigDecimal PaymentRate;

    @jakarta.persistence.Id
    @Column(name = "실적인정율", precision = 18, scale = 3)
    private BigDecimal performance2Rate;

    @jakarta.persistence.Id
    @Column(name = "인정실적")
    private Long Performance2;

    @jakarta.persistence.Id
    @Column(name = "비비례지급금액")
    private Long PaymentAmount22;

    @jakarta.persistence.Id
    @Column(name = "비비례지급율", precision = 18, scale = 3)
    private BigDecimal PaymentRate2;

    @jakarta.persistence.Id
    @Column(name = "총수수료금액")
    private Long CommissionAmount;

    @jakarta.persistence.Id
    @Column(name = "총수수료지급율", precision = 18, scale = 3)
    private BigDecimal CommissionPaymentRate;

    @jakarta.persistence.Id
    @Column(name = "최종수수료")
    private Long Commission;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "간사", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "참여율", precision = 18, scale = 3)
    private BigDecimal Rate;

    @jakarta.persistence.Id
    @Column(name = "단체할인율", precision = 18, scale = 3)
    private BigDecimal Rate2;

    @jakarta.persistence.Id
    @Column(name = "인수제한구분", length = 20)
    private String Category2;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String insurance;
        private String DateValue;
        private String Code;
        private String colUnnamed;
        private String Code2;
        private String Name;
        private String productCode;
        private String productName;
        private String contractorName;
        private String paymentCycle;
        private Long Premium;
        private String Category;
        private BigDecimal CommissionRate;
        private Long PaymentAmount2;
        private BigDecimal PaymentRate;
        private BigDecimal performance2Rate;
        private Long Performance2;
        private Long PaymentAmount22;
        private BigDecimal PaymentRate2;
        private Long CommissionAmount;
        private BigDecimal CommissionPaymentRate;
        private Long Commission;
        private Integer paymentInstallment;
        private String colUnnamed2;
        private BigDecimal Rate;
        private BigDecimal Rate2;
        private String Category2;
    }
}