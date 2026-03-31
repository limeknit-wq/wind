package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "수지차분석_지급수수료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ProfitLossAnalysisPaidCommission.Id.class)
public class ProfitLossAnalysisPaidCommission {

    @jakarta.persistence.Id
    @Column(name = "지급일자", length = 8)
    private String paymentDate;

    @jakarta.persistence.Id
    @Column(name = "계약코드")
    private Integer contractCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "계약코드", insertable = false, updatable = false)
    private ContractMaster contractMaster;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 20)
    private String employeeCode;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "제휴사", length = 10)
    private String partnerCompany;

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

    @Column(name = "GA조정성적")
    private Long gaAdjustedPerformance;

    @Column(name = "최초수입수수료금액")
    private Long initialIncomeCommissionAmount;

    @Column(name = "실제수입수수료금액")
    private Long actualIncomeCommissionAmount;

    @Column(name = "팀장OV")
    private Long teamLeaderOv;

    @Column(name = "지점장OV")
    private Long subBranchManagerOv;

    @Column(name = "사업부장OV")
    private Long divisionManagerOv;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "유지수수료SEQ")
    private Integer maintenanceCommissionSeq;

    @Column(name = "GA조정율", precision = 18, scale = 3)
    private BigDecimal gaAdjustmentRate;

    @Column(name = "지급율", precision = 18, scale = 3)
    private BigDecimal paymentRate;

    @Column(name = "BC지급율", precision = 18, scale = 3)
    private BigDecimal bcPaymentRate;

    @Column(name = "최초예상지급액")
    private Long initialExpectedPayment;

    @Column(name = "예상지급액")
    private Long expectedPayment;

    @Column(name = "미납회차")
    private Integer unpaidInstallment;

    @Column(name = "미지급액")
    private Long unpaidAmount;

    @Column(name = "예외구분", length = 1)
    private String exceptionType;

    @Column(name = "수수료직급코드", insertable = false, updatable = false)
    private Integer commissionPositionCodeValue;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "수수료직급코드")
    private CommissionPositionCode commissionPositionCode;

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
        private String paymentDate;
        private Integer contractCode;
        private String employeeCode;
    }
}
