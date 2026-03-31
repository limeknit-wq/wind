package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "수지차분석_미래에셋생명")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ProfitLossAnalysisMiraeAsset.Id.class)
public class ProfitLossAnalysisMiraeAsset {

    @jakarta.persistence.Id
    @Column(name = "마감일자", length = 8)
    private String closingDate;

    @jakarta.persistence.Id
    @Column(name = "계약코드")
    private Integer contractCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "계약코드", insertable = false, updatable = false)
    private ContractMaster contractMaster;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "제휴사", length = 10)
    private String partnerCompany;

    @Column(name = "사원코드", length = 20)
    private String employeeCode;

    @Column(name = "계약구분", length = 20)
    private String contractType;

    @Column(name = "상품종류", length = 20)
    private String productCategory;

    @Column(name = "납입보험료")
    private Long paidInsurancePremium;

    @Column(name = "환산보험료")
    private Long convertedInsurancePremium;

    @Column(name = "환산보험료2차년")
    private Long convertedInsurancePremium2ndYear;

    @Column(name = "환산보험료3차년")
    private Long convertedInsurancePremium3rdYear;

    @Column(name = "효율성적")
    private Long efficiencyPerformance;

    @Column(name = "유지성적")
    private Long maintenancePerformance;

    @Column(name = "분급회차")
    private Integer installmentPaymentCount;

    @Column(name = "유지분급회차")
    private Integer maintenanceInstallmentPaymentCount;

    @Column(name = "성과수수료")
    private Long performanceCommission;

    @Column(name = "계약관리수수료")
    private Long contractManagementCommission;

    @Column(name = "GA관리수수료")
    private Long gaManagementCommission;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "지급율", precision = 13, scale = 3)
    private BigDecimal paymentRate;

    @Column(name = "BC지급율", precision = 13, scale = 3)
    private BigDecimal bcPaymentRate;

    @Column(name = "최초예상지급액")
    private Long initialExpectedPayment;

    @Column(name = "예상지급액")
    private Long expectedPayment;

    @Column(name = "생성일자", length = 8)
    private String creationDate;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closingDate;
        private Integer contractCode;
    }
}
