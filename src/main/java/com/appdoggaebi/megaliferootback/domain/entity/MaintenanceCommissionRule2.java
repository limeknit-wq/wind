package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "유지수수료규정2")
@IdClass(MaintenanceCommissionRule2.Id.class)
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class MaintenanceCommissionRule2 {

    @jakarta.persistence.Id
    @Column(name = "본부", length = 7)
    private String headquarters;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "본부", insertable = false, updatable = false)
    private Headquarters headquartersEntity;

    @jakarta.persistence.Id
    @Column(name = "지사", length = 7)
    private String branch;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "지사", insertable = false, updatable = false)
    private Branch branchEntity;

    @jakarta.persistence.Id
    @Column(name = "지점", length = 7)
    private String subBranch;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "지점", insertable = false, updatable = false)
    private SubBranch subBranchEntity;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 20)
    private String insuranceCompanyCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "보험사코드", insertable = false, updatable = false)
    private InsuranceCompanyCode insuranceCompanyCodeEntity;

    @jakarta.persistence.Id
    @Column(name = "보험사구분", length = 6)
    private String insuranceCompanyType;

    @jakarta.persistence.Id
    @Column(name = "상품구분", length = 10)
    private String productType;

    @jakarta.persistence.Id
    @Column(name = "납입시작")
    private Integer paymentStart;

    @jakarta.persistence.Id
    @Column(name = "납입종료")
    private Integer paymentEnd;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 20)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 20)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "지급기준", length = 20)
    private String paymentCriteria;

    @jakarta.persistence.Id
    @Column(name = "시작일자", length = 8)
    private String startDate;

    @jakarta.persistence.Id
    @Column(name = "종료일자", length = 8)
    private String endDate;

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Integer seq;

    @Column(name = "총지급회차")
    private Integer totalPaymentInstallment;

    @Column(name = "총지급율", precision = 18, scale = 3)
    private BigDecimal totalPaymentRate;

    @Column(name = "선지급월")
    private Integer advancePaymentMonth;

    @Column(name = "연체", precision = 18, scale = 3)
    private BigDecimal overdue;

    @Column(name = "수금이관", precision = 18, scale = 3)
    private BigDecimal collectionTransfer;

    @Column(name = "보험보증", length = 1)
    private String insuranceGuarantee;

    @Column(name = "초회수수료율", precision = 18, scale = 3)
    private BigDecimal firstCommissionRate;

    @Column(name = "초회지급기준", length = 20)
    private String firstPaymentCriteria;

    @Column(name = "지급율01", precision = 18, scale = 3)
    private BigDecimal payRate01;

    @Column(name = "지급율02", precision = 18, scale = 3)
    private BigDecimal payRate02;

    @Column(name = "지급율03", precision = 18, scale = 3)
    private BigDecimal payRate03;

    @Column(name = "지급율04", precision = 18, scale = 3)
    private BigDecimal payRate04;

    @Column(name = "지급율05", precision = 18, scale = 3)
    private BigDecimal payRate05;

    @Column(name = "지급율06", precision = 18, scale = 3)
    private BigDecimal payRate06;

    @Column(name = "지급율07", precision = 18, scale = 3)
    private BigDecimal payRate07;

    @Column(name = "지급율08", precision = 18, scale = 3)
    private BigDecimal payRate08;

    @Column(name = "지급율09", precision = 18, scale = 3)
    private BigDecimal payRate09;

    @Column(name = "지급율10", precision = 18, scale = 3)
    private BigDecimal payRate10;

    @Column(name = "지급율11", precision = 18, scale = 3)
    private BigDecimal payRate11;

    @Column(name = "지급율12", precision = 18, scale = 3)
    private BigDecimal payRate12;

    @Column(name = "지급율13", precision = 18, scale = 3)
    private BigDecimal payRate13;

    @Column(name = "지급율14", precision = 18, scale = 3)
    private BigDecimal payRate14;

    @Column(name = "지급율15", precision = 18, scale = 3)
    private BigDecimal payRate15;

    @Column(name = "지급율16", precision = 18, scale = 3)
    private BigDecimal payRate16;

    @Column(name = "지급율17", precision = 18, scale = 3)
    private BigDecimal payRate17;

    @Column(name = "지급율18", precision = 18, scale = 3)
    private BigDecimal payRate18;

    @Column(name = "지급율19", precision = 18, scale = 3)
    private BigDecimal payRate19;

    @Column(name = "지급율20", precision = 18, scale = 3)
    private BigDecimal payRate20;

    @Column(name = "지급율21", precision = 18, scale = 3)
    private BigDecimal payRate21;

    @Column(name = "지급율22", precision = 18, scale = 3)
    private BigDecimal payRate22;

    @Column(name = "지급율23", precision = 18, scale = 3)
    private BigDecimal payRate23;

    @Column(name = "지급율24", precision = 18, scale = 3)
    private BigDecimal payRate24;

    @Column(name = "지급율25", precision = 18, scale = 3)
    private BigDecimal payRate25;

    @Column(name = "지급율26", precision = 18, scale = 3)
    private BigDecimal payRate26;

    @Column(name = "지급율27", precision = 18, scale = 3)
    private BigDecimal payRate27;

    @Column(name = "지급율28", precision = 18, scale = 3)
    private BigDecimal payRate28;

    @Column(name = "지급율29", precision = 18, scale = 3)
    private BigDecimal payRate29;

    @Column(name = "지급율30", precision = 18, scale = 3)
    private BigDecimal payRate30;

    @Column(name = "지급율31", precision = 18, scale = 3)
    private BigDecimal payRate31;

    @Column(name = "지급율32", precision = 18, scale = 3)
    private BigDecimal payRate32;

    @Column(name = "지급율33", precision = 18, scale = 3)
    private BigDecimal payRate33;

    @Column(name = "지급율34", precision = 18, scale = 3)
    private BigDecimal payRate34;

    @Column(name = "지급율35", precision = 18, scale = 3)
    private BigDecimal payRate35;

    @Column(name = "지급율36", precision = 18, scale = 3)
    private BigDecimal payRate36;

    @Column(name = "구분", length = 50)
    private String category;

    @Column(name = "종료구분", columnDefinition = "char(1)")
    private String endType;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String headquarters;
        private String branch;
        private String subBranch;
        private String insuranceCompanyCode;
        private String insuranceCompanyType;
        private String productType;
        private Integer paymentStart;
        private Integer paymentEnd;
        private String paymentCycle;
        private String productCode;
        private String productName;
        private String paymentCriteria;
        private String startDate;
        private String endDate;
        private Integer seq;
    }
}
