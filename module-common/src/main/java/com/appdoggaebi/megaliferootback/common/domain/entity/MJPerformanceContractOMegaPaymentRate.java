package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "모집성과계약_오메가지급율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(MJPerformanceContractOMegaPaymentRate.Id.class)
public class MJPerformanceContractOMegaPaymentRate {

    @jakarta.persistence.Id
    @Column(name = "타입", length = 255)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "보험사", length = 255)
    private String insuranceCompany;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 255)
    private String insuranceType;

    @jakarta.persistence.Id
    @Column(name = "필터", length = 255)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "타입설명", length = 255)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "K율개편년월", length = 6)
    private String kRate;

    @jakarta.persistence.Id
    @Column(name = "K율", columnDefinition = "float")
    private Double kRate2;

    @jakarta.persistence.Id
    @Column(name = "총지급율", columnDefinition = "float")
    private Double totalPaymentRate;

    @jakarta.persistence.Id
    @Column(name = "모집1회", columnDefinition = "float")
    private Double col1;

    @jakarta.persistence.Id
    @Column(name = "성과지급율", columnDefinition = "float")
    private Double performancePaymentRate;

    @jakarta.persistence.Id
    @Column(name = "선지급지급율", columnDefinition = "float")
    private Double advancePaymentPaymentRate;

    @jakarta.persistence.Id
    @Column(name = "유지2회", columnDefinition = "float")
    private Double maintenance2;

    @jakarta.persistence.Id
    @Column(name = "유지3회", columnDefinition = "float")
    private Double maintenance3;

    @jakarta.persistence.Id
    @Column(name = "유지4회", columnDefinition = "float")
    private Double maintenance4;

    @jakarta.persistence.Id
    @Column(name = "유지5회", columnDefinition = "float")
    private Double maintenance5;

    @jakarta.persistence.Id
    @Column(name = "유지6회", columnDefinition = "float")
    private Double maintenance6;

    @jakarta.persistence.Id
    @Column(name = "유지7회", columnDefinition = "float")
    private Double maintenance7;

    @jakarta.persistence.Id
    @Column(name = "유지8회", columnDefinition = "float")
    private Double maintenance8;

    @jakarta.persistence.Id
    @Column(name = "유지9회", columnDefinition = "float")
    private Double maintenance9;

    @jakarta.persistence.Id
    @Column(name = "유지10회", columnDefinition = "float")
    private Double maintenance10;

    @jakarta.persistence.Id
    @Column(name = "유지11회", columnDefinition = "float")
    private Double maintenance11;

    @jakarta.persistence.Id
    @Column(name = "유지12회", columnDefinition = "float")
    private Double maintenance12;

    @jakarta.persistence.Id
    @Column(name = "유지13회", columnDefinition = "float")
    private Double maintenance13;

    @jakarta.persistence.Id
    @Column(name = "유지14회", columnDefinition = "float")
    private Double maintenance14;

    @jakarta.persistence.Id
    @Column(name = "유지15회", columnDefinition = "float")
    private Double maintenance15;

    @jakarta.persistence.Id
    @Column(name = "유지16회", columnDefinition = "float")
    private Double maintenance16;

    @jakarta.persistence.Id
    @Column(name = "유지17회", columnDefinition = "float")
    private Double maintenance17;

    @jakarta.persistence.Id
    @Column(name = "유지18회", columnDefinition = "float")
    private Double maintenance18;

    @jakarta.persistence.Id
    @Column(name = "유지19회", columnDefinition = "float")
    private Double maintenance19;

    @jakarta.persistence.Id
    @Column(name = "유지20회", columnDefinition = "float")
    private Double maintenance20;

    @jakarta.persistence.Id
    @Column(name = "유지21회", columnDefinition = "float")
    private Double maintenance21;

    @jakarta.persistence.Id
    @Column(name = "유지22회", columnDefinition = "float")
    private Double maintenance22;

    @jakarta.persistence.Id
    @Column(name = "유지23회", columnDefinition = "float")
    private Double maintenance23;

    @jakarta.persistence.Id
    @Column(name = "유지24회", columnDefinition = "float")
    private Double maintenance24;

    @jakarta.persistence.Id
    @Column(name = "유지25회", columnDefinition = "float")
    private Double maintenance25;

    @jakarta.persistence.Id
    @Column(name = "유지26회", columnDefinition = "float")
    private Double maintenance26;

    @jakarta.persistence.Id
    @Column(name = "유지27회", columnDefinition = "float")
    private Double maintenance27;

    @jakarta.persistence.Id
    @Column(name = "유지28회", columnDefinition = "float")
    private Double maintenance28;

    @jakarta.persistence.Id
    @Column(name = "유지29회", columnDefinition = "float")
    private Double maintenance29;

    @jakarta.persistence.Id
    @Column(name = "유지30회", columnDefinition = "float")
    private Double maintenance30;

    @jakarta.persistence.Id
    @Column(name = "유지31회", columnDefinition = "float")
    private Double maintenance31;

    @jakarta.persistence.Id
    @Column(name = "유지32회", columnDefinition = "float")
    private Double maintenance32;

    @jakarta.persistence.Id
    @Column(name = "유지33회", columnDefinition = "float")
    private Double maintenance33;

    @jakarta.persistence.Id
    @Column(name = "유지34회", columnDefinition = "float")
    private Double maintenance34;

    @jakarta.persistence.Id
    @Column(name = "유지35회", columnDefinition = "float")
    private Double maintenance35;

    @jakarta.persistence.Id
    @Column(name = "유지36회", columnDefinition = "float")
    private Double maintenance36;

    @jakarta.persistence.Id
    @Column(name = "환산P기준", length = 255)
    private String conversionPStandard;

    @jakarta.persistence.Id
    @Column(name = "연체지급율", columnDefinition = "float")
    private Double overduePaymentRate;

    @jakarta.persistence.Id
    @Column(name = "부활지급율", columnDefinition = "float")
    private Double PaymentRate;

    @jakarta.persistence.Id
    @Column(name = "기준수정율", columnDefinition = "float")
    private Double standardRate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String colUnnamed;
        private String insuranceCompany;
        private String insuranceType;
        private String colUnnamed2;
        private String Name;
        private String kRate;
        private Double kRate2;
        private Double totalPaymentRate;
        private Double col1;
        private Double performancePaymentRate;
        private Double advancePaymentPaymentRate;
        private Double maintenance2;
        private Double maintenance3;
        private Double maintenance4;
        private Double maintenance5;
        private Double maintenance6;
        private Double maintenance7;
        private Double maintenance8;
        private Double maintenance9;
        private Double maintenance10;
        private Double maintenance11;
        private Double maintenance12;
        private Double maintenance13;
        private Double maintenance14;
        private Double maintenance15;
        private Double maintenance16;
        private Double maintenance17;
        private Double maintenance18;
        private Double maintenance19;
        private Double maintenance20;
        private Double maintenance21;
        private Double maintenance22;
        private Double maintenance23;
        private Double maintenance24;
        private Double maintenance25;
        private Double maintenance26;
        private Double maintenance27;
        private Double maintenance28;
        private Double maintenance29;
        private Double maintenance30;
        private Double maintenance31;
        private Double maintenance32;
        private Double maintenance33;
        private Double maintenance34;
        private Double maintenance35;
        private Double maintenance36;
        private String conversionPStandard;
        private Double overduePaymentRate;
        private Double PaymentRate;
        private Double standardRate;
    }
}