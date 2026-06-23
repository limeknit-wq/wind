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
@Table(name = "유지수수료규정_지급율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(MaintenanceCommissionRulePaymentRate.Id.class)
public class MaintenanceCommissionRulePaymentRate {

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Integer seq;

    @jakarta.persistence.Id
    @Column(name = "본부", length = 10)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "지사", length = 10)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "지급구분코드", length = 5)
    private String paymentTypeCode;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 20)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "수수료구분", length = 50)
    private String commissionType;

    @jakarta.persistence.Id
    @Column(name = "계약종류", length = 50)
    private String contractKind;

    @jakarta.persistence.Id
    @Column(name = "보종종류", length = 50)
    private String insuranceTypeKind;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 20)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "시작일자", length = 8)
    private String startDate;

    @jakarta.persistence.Id
    @Column(name = "종료일자", length = 8)
    private String endDate;

    @Column(name = "지급구분명", length = 30)
    private String paymentTypeName;

    @Column(name = "보험사구분", length = 6)
    private String insuranceCompanyType;

    @Column(name = "총지급회차")
    private Integer totalPaymentInstallment;

    @Column(name = "총지급율", precision = 18, scale = 3)
    private BigDecimal totalPaymentRate;

    @Column(name = "지급율01", precision = 18, scale = 3)
    private BigDecimal paymentRate01;

    @Column(name = "지급율02", precision = 18, scale = 3)
    private BigDecimal paymentRate02;

    @Column(name = "지급율03", precision = 18, scale = 3)
    private BigDecimal paymentRate03;

    @Column(name = "지급율04", precision = 18, scale = 3)
    private BigDecimal paymentRate04;

    @Column(name = "지급율05", precision = 18, scale = 3)
    private BigDecimal paymentRate05;

    @Column(name = "지급율06", precision = 18, scale = 3)
    private BigDecimal paymentRate06;

    @Column(name = "지급율07", precision = 18, scale = 3)
    private BigDecimal paymentRate07;

    @Column(name = "지급율08", precision = 18, scale = 3)
    private BigDecimal paymentRate08;

    @Column(name = "지급율09", precision = 18, scale = 3)
    private BigDecimal paymentRate09;

    @Column(name = "지급율10", precision = 18, scale = 3)
    private BigDecimal paymentRate10;

    @Column(name = "지급율11", precision = 18, scale = 3)
    private BigDecimal paymentRate11;

    @Column(name = "지급율12", precision = 18, scale = 3)
    private BigDecimal paymentRate12;

    @Column(name = "지급율13", precision = 18, scale = 3)
    private BigDecimal paymentRate13;

    @Column(name = "지급율14", precision = 18, scale = 3)
    private BigDecimal paymentRate14;

    @Column(name = "지급율15", precision = 18, scale = 3)
    private BigDecimal paymentRate15;

    @Column(name = "지급율16", precision = 18, scale = 3)
    private BigDecimal paymentRate16;

    @Column(name = "지급율17", precision = 18, scale = 3)
    private BigDecimal paymentRate17;

    @Column(name = "지급율18", precision = 18, scale = 3)
    private BigDecimal paymentRate18;

    @Column(name = "지급율19", precision = 18, scale = 3)
    private BigDecimal paymentRate19;

    @Column(name = "지급율20", precision = 18, scale = 3)
    private BigDecimal paymentRate20;

    @Column(name = "지급율21", precision = 18, scale = 3)
    private BigDecimal paymentRate21;

    @Column(name = "지급율22", precision = 18, scale = 3)
    private BigDecimal paymentRate22;

    @Column(name = "지급율23", precision = 18, scale = 3)
    private BigDecimal paymentRate23;

    @Column(name = "지급율24", precision = 18, scale = 3)
    private BigDecimal paymentRate24;

    @Column(name = "지급율25", precision = 18, scale = 3)
    private BigDecimal paymentRate25;

    @Column(name = "지급율26", precision = 18, scale = 3)
    private BigDecimal paymentRate26;

    @Column(name = "지급율27", precision = 18, scale = 3)
    private BigDecimal paymentRate27;

    @Column(name = "지급율28", precision = 18, scale = 3)
    private BigDecimal paymentRate28;

    @Column(name = "지급율29", precision = 18, scale = 3)
    private BigDecimal paymentRate29;

    @Column(name = "지급율30", precision = 18, scale = 3)
    private BigDecimal paymentRate30;

    @Column(name = "지급율31", precision = 18, scale = 3)
    private BigDecimal paymentRate31;

    @Column(name = "지급율32", precision = 18, scale = 3)
    private BigDecimal paymentRate32;

    @Column(name = "지급율33", precision = 18, scale = 3)
    private BigDecimal paymentRate33;

    @Column(name = "지급율34", precision = 18, scale = 3)
    private BigDecimal paymentRate34;

    @Column(name = "지급율35", precision = 18, scale = 3)
    private BigDecimal paymentRate35;

    @Column(name = "지급율36", precision = 18, scale = 3)
    private BigDecimal paymentRate36;

    @Column(name = "사용구분", columnDefinition = "char(1)")
    private String usageType;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Integer seq;
        private String headquartersCode;
        private String branchCode;
        private String subBranchCode;
        private String paymentTypeCode;
        private String insuranceCompanyCode;
        private String commissionType;
        private String contractKind;
        private String insuranceTypeKind;
        private String productCode;
        private String productName;
        private String paymentCycle;
        private String startDate;
        private String endDate;
    }
}