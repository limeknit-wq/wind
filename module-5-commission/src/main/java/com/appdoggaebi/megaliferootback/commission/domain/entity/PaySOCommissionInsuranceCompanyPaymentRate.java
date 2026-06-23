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
@Table(name = "Pay_수입수수료_보험사지급율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PaySOCommissionInsuranceCompanyPaymentRate.Id.class)
public class PaySOCommissionInsuranceCompanyPaymentRate {

    @jakarta.persistence.Id
    @Column(name = "지급년월", length = 6)
    private String payment;

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "팩터코드", length = 50)
    private String Code;

    @Column(name = "팩터명", length = 100)
    private String Name;

    @Column(name = "원수사지급율", columnDefinition = "float")
    private Double paymentRateAlt;

    @Column(name = "지급율", columnDefinition = "float")
    private Double paymentRate;

    @Column(name = "FC지급율", columnDefinition = "float")
    private Double fCPaymentRate;

    @Column(name = "OA여부", length = 1)
    private String oAYn;

    @Column(name = "사용여부", length = 1)
    private String useYn;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "등록자", length = 20)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정자", length = 20)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String payment;
        private String performanceMonth;
        private String insuranceCompanyCode;
        private String Code;
    }
}