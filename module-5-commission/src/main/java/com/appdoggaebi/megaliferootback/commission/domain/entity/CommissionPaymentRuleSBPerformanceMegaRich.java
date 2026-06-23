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

@Entity
@Table(name = "수수료지급규정_생보성과_메가리치")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommissionPaymentRuleSBPerformanceMegaRich.Id.class)
public class CommissionPaymentRuleSBPerformanceMegaRich {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "사업단코드", length = 15)
    private String businessUnitCode2;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 15)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "상품구분", length = 30)
    private String productType;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 15)
    private String employeeCode;

    @Column(name = "지급율01", precision = 18, scale = 3)
    private BigDecimal paymentRate01;

    @Column(name = "지급율15", precision = 18, scale = 3)
    private BigDecimal paymentRate15;

    @Column(name = "지급율16", precision = 18, scale = 3)
    private BigDecimal paymentRate16;

    @Column(name = "지급율17", precision = 18, scale = 3)
    private BigDecimal paymentRate17;

    @Column(name = "비고", length = 500)
    private String remarks;

    @Column(name = "등록사원코드", length = 15)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 15)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String businessUnitCode2;
        private String insuranceCompanyCode;
        private String productType;
        private String employeeCode;
    }
}