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
@Table(name = "지급_자동차수수료규정")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PaymentAutoCommissionRule.Id.class)
public class PaymentAutoCommissionRule {

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "지급구분", length = 20)
    private String paymentType;

    @jakarta.persistence.Id
    @Column(name = "지급율")
    private Integer paymentRate;

    @jakarta.persistence.Id
    @Column(name = "등록자", length = 15)
    private String registrar;

    @jakarta.persistence.Id
    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String headquartersCode;
        private String insuranceCompanyCode;
        private String paymentType;
        private Integer paymentRate;
        private String registrar;
        private LocalDateTime systemDate;
    }
}