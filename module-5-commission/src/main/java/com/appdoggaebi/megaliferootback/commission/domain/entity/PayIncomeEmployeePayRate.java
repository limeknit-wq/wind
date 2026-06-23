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
import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 지급_수입기준사원지급율 — 사원지급율등록(A) 화면
 * SP: P_지급_수입기준사원지급율_조회
 */
@Entity
@Table(name = "지급_수입기준사원지급율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayIncomeEmployeePayRate.Id.class)
public class PayIncomeEmployeePayRate {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 9)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "시작일자", length = 10)
    private String startDate;

    @jakarta.persistence.Id
    @Column(name = "종료일자", length = 10)
    private String endDate;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "보험사구분", length = 20)
    private String insuranceCompanyType;

    @jakarta.persistence.Id
    @Column(name = "상품보종", length = 20)
    private String productType;

    @Column(name = "수수료등급", length = 10)
    private String commissionGrade;

    @Column(name = "선지급개월")
    private Integer advancePaymentMonths;

    @Column(name = "초회지급율", precision = 6, scale = 3)
    private BigDecimal firstPaymentRate;

    @Column(name = "유지지급율", precision = 6, scale = 3)
    private BigDecimal maintenancePaymentRate;

    @Column(name = "일반지급율", precision = 6, scale = 3)
    private BigDecimal generalPaymentRate;

    @Column(name = "자동차지급율", precision = 6, scale = 3)
    private BigDecimal autoPaymentRate;

    @Column(name = "수금지급율", precision = 6, scale = 3)
    private BigDecimal collectionPaymentRate;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String employeeCode;
        private String startDate;
        private String endDate;
        private String insuranceCompanyCode;
        private String insuranceCompanyType;
        private String productType;
    }
}
