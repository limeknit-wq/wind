package com.appdoggaebi.megaliferootback.contract.domain.entity;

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

@Entity
@Table(name = "RAW2_하나생명_환수")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HanaLifeRefund.Id.class)
public class Raw2HanaLifeRefund {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "마감월도", length = 10)
    private String closing;

    @jakarta.persistence.Id
    @Column(name = "수금제휴사", length = 50)
    private String PartnerCompany;

    @jakarta.persistence.Id
    @Column(name = "수금제휴사코드", length = 50)
    private String PartnerCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "모집사용인점포명", length = 50)
    private String AgentStoreName;

    @jakarta.persistence.Id
    @Column(name = "모집사용인명", length = 50)
    private String AgentName;

    @jakarta.persistence.Id
    @Column(name = "모집사용인코드", length = 10)
    private String recruitAgentCode;

    @jakarta.persistence.Id
    @Column(name = "모집사용인점포코드", length = 10)
    private String AgentStoreCode;

    @jakarta.persistence.Id
    @Column(name = "선지급구분명", length = 50)
    private String advancePaymentCategoryName;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 10)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "납입방법명", length = 10)
    private String paymentMethodName;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "승환환산성적")
    private Long Conversion;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "월납환산보험료")
    private Long ConvertedPremium;

    @jakarta.persistence.Id
    @Column(name = "초년도환산성적")
    private Long YearConversion;

    @jakarta.persistence.Id
    @Column(name = "차년도환산성적")
    private Long YearConversion2;

    @jakarta.persistence.Id
    @Column(name = "계약상태명", length = 50)
    private String contractStatusName;

    @jakarta.persistence.Id
    @Column(name = "처리일자", length = 10)
    private String processDate;

    @jakarta.persistence.Id
    @Column(name = "납입기간")
    private Long colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 10)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "가입금액")
    private Long Amount;

    @jakarta.persistence.Id
    @Column(name = "저축성여부", length = 1)
    private String Yn;

    @jakarta.persistence.Id
    @Column(name = "계약자성명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "경과횟수")
    private Long colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "환수개월수")
    private Long refund;

    @jakarta.persistence.Id
    @Column(name = "환수수수료합계")
    private Long refundCommissionTotal;

    @jakarta.persistence.Id
    @Column(name = "환수해지구분명", length = 50)
    private String refundCategoryName;

    @jakarta.persistence.Id
    @Column(name = "해약구분명", length = 50)
    private String CategoryName;

    @jakarta.persistence.Id
    @Column(name = "납입월도", length = 10)
    private String paymentMonth;

    @jakarta.persistence.Id
    @Column(name = "입금일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "지급개월수", length = 10)
    private String payment;

    @jakarta.persistence.Id
    @Column(name = "환수_일시납수수료")
    private Long refund_Commission;

    @jakarta.persistence.Id
    @Column(name = "환수_모집수수료1")
    private Long refund_Commission1;

    @jakarta.persistence.Id
    @Column(name = "환수_모집수수료2")
    private Long refund_Commission2;

    @jakarta.persistence.Id
    @Column(name = "환수_성과보너스")
    private Long refund_PerformanceBonus;

    @jakarta.persistence.Id
    @Column(name = "환수_계약관리")
    private Long refund_ContractManagement;

    @jakarta.persistence.Id
    @Column(name = "환수_장기유지")
    private Long refund_Maintenance;

    @jakarta.persistence.Id
    @Column(name = "모집제휴사", length = 50)
    private String PartnerCompany2;

    @jakarta.persistence.Id
    @Column(name = "모집제휴사코드", length = 50)
    private String PartnerCompanyCode2;

    @jakarta.persistence.Id
    @Column(name = "수금사용인명", length = 50)
    private String AgentName2;

    @jakarta.persistence.Id
    @Column(name = "수금사용인코드", length = 10)
    private String collectionAgentCode;

    @jakarta.persistence.Id
    @Column(name = "수금사용인점포명", length = 100)
    private String AgentStoreName2;

    @jakarta.persistence.Id
    @Column(name = "수금사용인점포코드", length = 10)
    private String AgentStoreCode2;

    @jakarta.persistence.Id
    @Column(name = "채널명", length = 50)
    private String channelName;

    @jakarta.persistence.Id
    @Column(name = "지점명", length = 50)
    private String subBranchName;

    @jakarta.persistence.Id
    @Column(name = "지급환수구분명", length = 10)
    private String paymentRefundTypeName;

    @jakarta.persistence.Id
    @Column(name = "일시납합계보험료")
    private Long totalPremiumAlt;

    @jakarta.persistence.Id
    @Column(name = "비일시납합계보험료")
    private Long TotalPremium2;

    @jakarta.persistence.Id
    @Column(name = "초회보험료")
    private Long firstPremium;

    @jakarta.persistence.Id
    @Column(name = "피보험자성명", length = 50)
    private String insuredName;

    @jakarta.persistence.Id
    @Column(name = "피보험자연령")
    private Long insured;

    @jakarta.persistence.Id
    @Column(name = "피보험자성별", length = 10)
    private String insuredGender;

    @jakarta.persistence.Id
    @Column(name = "수수료")
    private Long commission;

    @jakarta.persistence.Id
    @Column(name = "전략상품")
    private Long strategicProduct;

    @jakarta.persistence.Id
    @Column(name = "초회가입금액")
    private Long Amount2;

    @jakarta.persistence.Id
    @Column(name = "일시납합계보험료USD")
    private Long TotalPremiumUSD;

    @jakarta.persistence.Id
    @Column(name = "비일시납합계보험료USD")
    private Long TotalPremiumUSD2;

    @jakarta.persistence.Id
    @Column(name = "초회보험료USD")
    private Long firstPremiumUSD;

    @jakarta.persistence.Id
    @Column(name = "가입금액USD")
    private Long AmountUSD;

    @jakarta.persistence.Id
    @Column(name = "기준환율")
    private Long standardRate;

    @jakarta.persistence.Id
    @Column(name = "선납건수")
    private Long Count;

    @jakarta.persistence.Id
    @Column(name = "환산율1")
    private Long conversionRate1;

    @jakarta.persistence.Id
    @Column(name = "환산율2")
    private Long conversionRate2;

    @jakarta.persistence.Id
    @Column(name = "환수수수료_본인")
    private Long refundCommission;

    @jakarta.persistence.Id
    @Column(name = "환수수수료_본인외1")
    private Long refundCommission_1;

    @jakarta.persistence.Id
    @Column(name = "환수수수료_본인외2")
    private Long refundCommission_2;

    @jakarta.persistence.Id
    @Column(name = "환수수수료_본인외3")
    private Long refundCommission_3;

    @jakarta.persistence.Id
    @Column(name = "모집사원코드", length = 10)
    private String recruitEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "모집SM사원번호", length = 10)
    private String SMEmployeeNumber;

    @jakarta.persistence.Id
    @Column(name = "모집지점장사원번호", length = 10)
    private String SubBranchCodeEmployeeNumber;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String closing;
        private String PartnerCompany;
        private String PartnerCompanyCode;
        private String AgentStoreName;
        private String AgentName;
        private String recruitAgentCode;
        private String AgentStoreCode;
        private String advancePaymentCategoryName;
        private String policyNumber;
        private String paymentMethodName;
        private String contractDate;
        private Long Conversion;
        private Long totalPremium;
        private Long ConvertedPremium;
        private Long YearConversion;
        private Long YearConversion2;
        private String contractStatusName;
        private String processDate;
        private Long colUnnamed;
        private String productCode;
        private String productName;
        private Long Amount;
        private String Yn;
        private String contractorName;
        private Long colUnnamed2;
        private Long refund;
        private Long refundCommissionTotal;
        private String refundCategoryName;
        private String CategoryName;
        private String paymentMonth;
        private String DateValue;
        private String payment;
        private Long refund_Commission;
        private Long refund_Commission1;
        private Long refund_Commission2;
        private Long refund_PerformanceBonus;
        private Long refund_ContractManagement;
        private Long refund_Maintenance;
        private String PartnerCompany2;
        private String PartnerCompanyCode2;
        private String AgentName2;
        private String collectionAgentCode;
        private String AgentStoreName2;
        private String AgentStoreCode2;
        private String channelName;
        private String subBranchName;
        private String paymentRefundTypeName;
        private Long totalPremiumAlt;
        private Long TotalPremium2;
        private Long firstPremium;
        private String insuredName;
        private Long insured;
        private String insuredGender;
        private Long commission;
        private Long strategicProduct;
        private Long Amount2;
        private Long TotalPremiumUSD;
        private Long TotalPremiumUSD2;
        private Long firstPremiumUSD;
        private Long AmountUSD;
        private Long standardRate;
        private Long Count;
        private Long conversionRate1;
        private Long conversionRate2;
        private Long refundCommission;
        private Long refundCommission_1;
        private Long refundCommission_2;
        private Long refundCommission_3;
        private String recruitEmployeeCode;
        private String SMEmployeeNumber;
        private String SubBranchCodeEmployeeNumber;
    }
}