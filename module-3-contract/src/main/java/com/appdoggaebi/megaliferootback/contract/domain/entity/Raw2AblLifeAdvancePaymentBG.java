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

@Entity
@Table(name = "RAW2_ABL생명_선지급분급")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2AblLifeAdvancePaymentBG.Id.class)
public class Raw2AblLifeAdvancePaymentBG {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증번", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집사원코드", length = 50)
    private String recruitEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "수금사원코드", length = 50)
    private String collectionEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "선지급")
    private Long advancePayment;

    @jakarta.persistence.Id
    @Column(name = "분급")
    private Long colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "FYC201104이후")
    private Long fyc201104;

    @jakarta.persistence.Id
    @Column(name = "FYC201407이전")
    private Long fyc201407;

    @jakarta.persistence.Id
    @Column(name = "FYDC보장성")
    private Long fydc;

    @jakarta.persistence.Id
    @Column(name = "FYDC보장성외")
    private Long fydc2;

    @jakarta.persistence.Id
    @Column(name = "선지급DC환수1412이전")
    private Long advancePaymentDCRefund1412;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "계약수수료")
    private Long contractCommission;

    @jakarta.persistence.Id
    @Column(name = "초년도환산")
    private Long yearConversion;

    @jakarta.persistence.Id
    @Column(name = "보종코드", length = 50)
    private String insuranceTypeCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "납입방법", length = 50)
    private String paymentMethod;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Long installment;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "수수료1회")
    private Long commission1;

    @jakarta.persistence.Id
    @Column(name = "보험료")
    private Long premium;

    @jakarta.persistence.Id
    @Column(name = "환산보험료")
    private Long convertedPremium;

    @jakarta.persistence.Id
    @Column(name = "환수사유", length = 50)
    private String refund;

    @jakarta.persistence.Id
    @Column(name = "차년도유지수수료_선지급")
    private Long yearMaintenanceCommissionAdvancePayment;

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
        private String recruitEmployeeCode;
        private String collectionEmployeeCode;
        private Long advancePayment;
        private Long colUnnamed;
        private Long fyc201104;
        private Long fyc201407;
        private Long fydc;
        private Long fydc2;
        private Long advancePaymentDCRefund1412;
        private String contractDate;
        private Long contractCommission;
        private Long yearConversion;
        private String insuranceTypeCode;
        private String productName;
        private String paymentMethod;
        private Long installment;
        private String contractorName;
        private Long commission1;
        private Long premium;
        private Long convertedPremium;
        private String refund;
        private Long yearMaintenanceCommissionAdvancePayment;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}