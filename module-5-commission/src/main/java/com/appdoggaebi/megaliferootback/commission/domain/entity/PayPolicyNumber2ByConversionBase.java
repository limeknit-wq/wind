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
@Table(name = "Pay_증권번호별_환산기초")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayPolicyNumber2ByConversionBase.Id.class)
public class PayPolicyNumber2ByConversionBase {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "직상점포코드", length = 10)
    private String directStoreCode;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 15)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 20)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "상품종류", length = 20)
    private String productCategory;

    @jakarta.persistence.Id
    @Column(name = "자동차상세구분", length = 20)
    private String autoDetailType;

    @jakarta.persistence.Id
    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Long seq;

    @Column(name = "계약상태명", length = 20)
    private String contractStatusName;

    @Column(name = "보험사계약상태", length = 50)
    private String insuranceCompanyContractStatus;

    @Column(name = "보험사계약상세상태", length = 50)
    private String insuranceCompanyContractDetailStatus;

    @Column(name = "보험사납입방법", length = 20)
    private String insuranceCompanyPaymentMethod;

    @Column(name = "도래회차", length = 10)
    private String upcomingInstallment;

    @Column(name = "원도래회차", length = 10)
    private String upcomingInstallmentAlt;

    @Column(name = "연체회차")
    private Integer overdueInstallment;

    @Column(name = "미유지회차")
    private Integer MaintenanceInstallment;

    @Column(name = "종납회차")
    private Integer Installment;

    @Column(name = "종납월", length = 8)
    private String colUnnamed;

    @Column(name = "환수월도", length = 8)
    private String refund;

    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @Column(name = "원계약일자", length = 8)
    private String contractDateAlt;

    @Column(name = "원계약청약일자", length = 8)
    private String ContractDateValue;

    @Column(name = "상품구분", length = 100)
    private String productType;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "보종코드", length = 50)
    private String insuranceTypeCode;

    @Column(name = "지급타입", length = 50)
    private String payment;

    @Column(name = "계약자", length = 100)
    private String contractor;

    @Column(name = "피보험자", length = 100)
    private String insured;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "수입수수료계")
    private Long Commission;

    @Column(name = "환산보험료")
    private Long convertedPremium;

    @Column(name = "초년도환산보험료")
    private Long YearConvertedPremium;

    @Column(name = "환수환산보험료")
    private Long refundConvertedPremium;

    @Column(name = "부활환산보험료")
    private Long convertedPremiumAlt;

    @Column(name = "감액환산보험료")
    private Long ConvertedPremium2;

    @Column(name = "승환환산보험료")
    private Long ConvertedPremium3;

    @Column(name = "최종납입일", length = 8)
    private String lastPaymentDate;

    @Column(name = "연체여부", length = 1)
    private String overdueYn;

    @Column(name = "K율", precision = 10, scale = 5)
    private BigDecimal kRate;

    @Column(name = "K성적")
    private Long k;

    @Column(name = "정산성적")
    private Long settlement;

    @Column(name = "성과율", precision = 10, scale = 5)
    private BigDecimal performanceRate;

    @Column(name = "지급율", precision = 10, scale = 5)
    private BigDecimal paymentRate;

    @Column(name = "환수율", precision = 10, scale = 5)
    private BigDecimal refundRate;

    @Column(name = "초회유지수수료")
    private Long MaintenanceCommission;

    @Column(name = "성과수수료")
    private Long performanceCommission;

    @Column(name = "부활수수료")
    private Long Commission2;

    @Column(name = "환수수수료")
    private Long refundCommission;

    @Column(name = "선지급수수료")
    private Long advancePaymentCommission;

    @Column(name = "지급수수료계")
    private Long paidCommission;

    @Column(name = "정산대상여부", length = 1)
    private String settlementTargetYn;

    @Column(name = "마감여부", length = 1)
    private String closingYn;

    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @Column(name = "지사코드", length = 10)
    private String branchCode;

    @Column(name = "지점코드", length = 10)
    private String subBranchCode;

    @Column(name = "팀코드", length = 10)
    private String teamCode;

    @Column(name = "모집사원", length = 15)
    private String recruitEmployee;

    @Column(name = "수금사원", length = 15)
    private String collectionEmployee;

    @Column(name = "자료구분", length = 20)
    private String dataCategory;

    @Column(name = "용도구분", length = 20)
    private String Category;

    @Column(name = "수정자", length = 10)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "등록자", length = 10)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Column(name = "팀장코드", length = 10)
    private String teamCode2;

    @Column(name = "팀장OR율", precision = 10, scale = 5)
    private BigDecimal teamORRate;

    @Column(name = "팀장수수료")
    private Long teamCommission;

    @Column(name = "보유계약상태", length = 50)
    private String retentionContractStatus;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String directStoreCode;
        private String insuranceCompanyCode;
        private String policyNumber;
        private String employeeCode;
        private Integer paymentInstallment;
        private String contractStatus;
        private String productCategory;
        private String autoDetailType;
        private String paymentMethod;
        private Long seq;
    }
}