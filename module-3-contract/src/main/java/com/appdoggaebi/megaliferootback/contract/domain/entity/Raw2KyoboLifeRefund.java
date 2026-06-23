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
@Table(name = "RAW2_교보생명_환수")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2KyoboLifeRefund.Id.class)
public class Raw2KyoboLifeRefund {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "가입증서번호", length = 50)
    private String Number;

    @jakarta.persistence.Id
    @Column(name = "사원번호", length = 50)
    private String employeeNumber;

    @jakarta.persistence.Id
    @Column(name = "1차년환산월초")
    private Long col1Conversion;

    @jakarta.persistence.Id
    @Column(name = "2차년환산월초")
    private Long col2Conversion;

    @jakarta.persistence.Id
    @Column(name = "환수CGAP")
    private Long refundCGAP;

    @jakarta.persistence.Id
    @Column(name = "기지급고객설계")
    private Long PaymentCustomer;

    @jakarta.persistence.Id
    @Column(name = "기지급고객서비스")
    private Long PaymentCustomer2;

    @jakarta.persistence.Id
    @Column(name = "선지급수당환수")
    private Long advancePaymentRefund;

    @jakarta.persistence.Id
    @Column(name = "유지회차")
    private Long maintenanceInstallment;

    @jakarta.persistence.Id
    @Column(name = "월납환산초회료")
    private Long Conversion;

    @jakarta.persistence.Id
    @Column(name = "총환산월초")
    private Long totalConvertedMonthStart;

    @jakarta.persistence.Id
    @Column(name = "마감월도", length = 10)
    private String closing;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "환수사유", length = 50)
    private String refund;

    @jakarta.persistence.Id
    @Column(name = "성과1환수")
    private Long performance1Refund;

    @jakarta.persistence.Id
    @Column(name = "고성과GA우대환수")
    private Long PerformanceGARefund;

    @jakarta.persistence.Id
    @Column(name = "파트너GA수수료환수")
    private Long GACommissionRefund;

    @jakarta.persistence.Id
    @Column(name = "유지성과수수료환수")
    private Long maintenancePerformanceCommissionRefund;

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
        private String Number;
        private String employeeNumber;
        private Long col1Conversion;
        private Long col2Conversion;
        private Long refundCGAP;
        private Long PaymentCustomer;
        private Long PaymentCustomer2;
        private Long advancePaymentRefund;
        private Long maintenanceInstallment;
        private Long Conversion;
        private Long totalConvertedMonthStart;
        private String closing;
        private String productName;
        private String refund;
        private Long performance1Refund;
        private Long PerformanceGARefund;
        private Long GACommissionRefund;
        private Long maintenancePerformanceCommissionRefund;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}