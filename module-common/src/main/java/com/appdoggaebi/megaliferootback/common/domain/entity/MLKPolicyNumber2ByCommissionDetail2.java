package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "MLK_증권번호별수수료내역")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(MLKPolicyNumber2ByCommissionDetail2.Id.class)
public class MLKPolicyNumber2ByCommissionDetail2 {

    @jakarta.persistence.Id
    @Column(name = "마감년월", length = 8)
    private String closingMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집설계사코드", length = 50)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "모집설계사명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "계약년월", length = 10)
    private String contract;

    @jakarta.persistence.Id
    @Column(name = "계약커미션구분코드", length = 50)
    private String contractCategoryCode;

    @jakarta.persistence.Id
    @Column(name = "계약커미션구분명", length = 50)
    private String contractCategoryName;

    @jakarta.persistence.Id
    @Column(name = "수금설계사코드", length = 50)
    private String Code2;

    @jakarta.persistence.Id
    @Column(name = "수금설계사명", length = 50)
    private String Name2;

    @jakarta.persistence.Id
    @Column(name = "지급환수구분코드", length = 50)
    private String paymentRefundTypeCode;

    @jakarta.persistence.Id
    @Column(name = "지급환수구분명", length = 50)
    private String paymentRefundTypeName;

    @jakarta.persistence.Id
    @Column(name = "환수구분코드", length = 50)
    private String refundTypeCode;

    @jakarta.persistence.Id
    @Column(name = "환수구분명", length = 50)
    private String refundTypeName;

    @jakarta.persistence.Id
    @Column(name = "계약상태코드", length = 50)
    private String contractStatusCode;

    @jakarta.persistence.Id
    @Column(name = "계약상태명", length = 50)
    private String contractStatusName;

    @jakarta.persistence.Id
    @Column(name = "계약상세상태코드", length = 50)
    private String contractDetailStatusCode;

    @jakarta.persistence.Id
    @Column(name = "계약상세상태명", length = 50)
    private String contractDetailStatusName;

    @jakarta.persistence.Id
    @Column(name = "납입주기코드", length = 50)
    private String paymentCycleCode;

    @jakarta.persistence.Id
    @Column(name = "납입주기명", length = 50)
    private String paymentCycleName;

    @jakarta.persistence.Id
    @Column(name = "승환계약구분코드", length = 50)
    private String ContractTypeCode;

    @jakarta.persistence.Id
    @Column(name = "승환계약구분명", length = 50)
    private String ContractTypeName;

    @jakarta.persistence.Id
    @Column(name = "신계약시점SC금액")
    private Long ContractSCAmount;

    @jakarta.persistence.Id
    @Column(name = "SC금액")
    private Long sCAmount;

    @jakarta.persistence.Id
    @Column(name = "CS모집설계사구분코드", length = 50)
    private String cSCategoryCode;

    @jakarta.persistence.Id
    @Column(name = "CS모집설계사구분명", length = 50)
    private String cSCategoryName;

    @jakarta.persistence.Id
    @Column(name = "수당분배율", precision = 10, scale = 4)
    private BigDecimal Rate;

    @jakarta.persistence.Id
    @Column(name = "수당분배율_1", precision = 10, scale = 4)
    private BigDecimal Rate_1;

    @jakarta.persistence.Id
    @Column(name = "지급설계사코드", length = 50)
    private String paymentCode;

    @jakarta.persistence.Id
    @Column(name = "지급설계사명", length = 50)
    private String paymentName;

    @jakarta.persistence.Id
    @Column(name = "FSR산출커미션")
    private Long fSR;

    @jakarta.persistence.Id
    @Column(name = "FSR지급커미션")
    private Long fSRPayment;

    @jakarta.persistence.Id
    @Column(name = "FSR커미션지급율", precision = 10, scale = 4)
    private BigDecimal fSRPaymentRate;

    @jakarta.persistence.Id
    @Column(name = "FSR부활커미션")
    private Long fSR2;

    @jakarta.persistence.Id
    @Column(name = "FSR환수커미션")
    private Long fSRRefund;

    @jakarta.persistence.Id
    @Column(name = "최종납입횟수")
    private Integer colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "당월납입횟수")
    private Integer currentMonth;

    @jakarta.persistence.Id
    @Column(name = "FSR커미션누적지급율", precision = 10, scale = 4)
    private BigDecimal fSRPaymentRate2;

    @jakarta.persistence.Id
    @Column(name = "유지회차")
    private Integer maintenanceInstallment;

    @jakarta.persistence.Id
    @Column(name = "예상환수SC금액")
    private Long RefundSCAmount;

    @jakarta.persistence.Id
    @Column(name = "승환환수율", columnDefinition = "float")
    private Double RefundRate;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 200)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "비고", length = 100)
    private String remarks;

    @jakarta.persistence.Id
    @Column(name = "수정자", length = 20)
    private String modifier;

    @jakarta.persistence.Id
    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @jakarta.persistence.Id
    @Column(name = "등록자", length = 20)
    private String registrar;

    @jakarta.persistence.Id
    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closingMonth;
        private String policyNumber;
        private String Code;
        private String Name;
        private String contract;
        private String contractCategoryCode;
        private String contractCategoryName;
        private String Code2;
        private String Name2;
        private String paymentRefundTypeCode;
        private String paymentRefundTypeName;
        private String refundTypeCode;
        private String refundTypeName;
        private String contractStatusCode;
        private String contractStatusName;
        private String contractDetailStatusCode;
        private String contractDetailStatusName;
        private String paymentCycleCode;
        private String paymentCycleName;
        private String ContractTypeCode;
        private String ContractTypeName;
        private Long ContractSCAmount;
        private Long sCAmount;
        private String cSCategoryCode;
        private String cSCategoryName;
        private BigDecimal Rate;
        private BigDecimal Rate_1;
        private String paymentCode;
        private String paymentName;
        private Long fSR;
        private Long fSRPayment;
        private BigDecimal fSRPaymentRate;
        private Long fSR2;
        private Long fSRRefund;
        private Integer colUnnamed;
        private Integer currentMonth;
        private BigDecimal fSRPaymentRate2;
        private Integer maintenanceInstallment;
        private Long RefundSCAmount;
        private Double RefundRate;
        private String productCode;
        private String productName;
        private String remarks;
        private String modifier;
        private LocalDateTime modifyDate;
        private String registrar;
        private LocalDateTime registerDate;
    }
}