package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "수지차분석_지급수수료_OV")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ProfitLossAnalysisPaidCommissionOv.Id.class)
public class ProfitLossAnalysisPaidCommissionOv {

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
    @Column(name = "사원코드", length = 9)
    private String employeeCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "사원코드", insertable = false, updatable = false)
    private Employee employee;

    @jakarta.persistence.Id
    @Column(name = "수금사원코드", length = 9)
    private String collectionEmployeeCode;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "제휴사", length = 10)
    private String partnerCompany;

    @Column(name = "본부코드", length = 15)
    private String headquartersCode;

    @Column(name = "지사코드", length = 15)
    private String branchCode;

    @Column(name = "지점코드", length = 15)
    private String subBranchCode;

    @Column(name = "팀코드", length = 15)
    private String teamCode;

    @Column(name = "수수료구분", length = 30)
    private String commissionType;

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
        private String collectionEmployeeCode;
    }
}
