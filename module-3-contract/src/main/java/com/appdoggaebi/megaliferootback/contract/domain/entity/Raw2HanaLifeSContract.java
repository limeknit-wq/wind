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
@Table(name = "RAW2_하나생명_신계약")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HanaLifeSContract.Id.class)
public class Raw2HanaLifeSContract {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "마감월도", length = 10)
    private String closing;

    @jakarta.persistence.Id
    @Column(name = "지점명", length = 50)
    private String subBranchName;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 50)
    private String subBranchCode;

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
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "월납환산보험료")
    private Long ConvertedPremium;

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
    @Column(name = "승환환산성적")
    private Long Conversion;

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
    @Column(name = "피보험자성명", length = 50)
    private String insuredName;

    @jakarta.persistence.Id
    @Column(name = "피보험자연령")
    private Long insured;

    @jakarta.persistence.Id
    @Column(name = "피보험자성별", length = 10)
    private String insuredGender;

    @jakarta.persistence.Id
    @Column(name = "납입횟수")
    private Long colUnnamed2;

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
    @Column(name = "수수료")
    private Long commission;

    @jakarta.persistence.Id
    @Column(name = "특약개수")
    private Long colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "주계약보험료")
    private Long ContractPremium;

    @jakarta.persistence.Id
    @Column(name = "특약보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "납입월도", length = 10)
    private String paymentMonth;

    @jakarta.persistence.Id
    @Column(name = "입금일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "전략상품", length = 50)
    private String strategicProduct;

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
    @Column(name = "지급환수구분명", length = 10)
    private String paymentRefundTypeName;

    @jakarta.persistence.Id
    @Column(name = "환수해지구분명", length = 50)
    private String refundCategoryName;

    @jakarta.persistence.Id
    @Column(name = "환수수수료_본인외2")
    private Long refundCommission_2;

    @jakarta.persistence.Id
    @Column(name = "환수수수료_본인외3")
    private Long refundCommission_3;

    @jakarta.persistence.Id
    @Column(name = "모집SM사원번호", length = 50)
    private String SMEmployeeNumber;

    @jakarta.persistence.Id
    @Column(name = "모집지점장사원번호", length = 50)
    private String SubBranchCodeEmployeeNumber;

    @jakarta.persistence.Id
    @Column(name = "모집사원코드", length = 50)
    private String recruitEmployeeCode;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String closing;
        private String subBranchName;
        private String subBranchCode;
        private String AgentStoreName;
        private String AgentName;
        private String recruitAgentCode;
        private String AgentStoreCode;
        private String advancePaymentCategoryName;
        private String policyNumber;
        private String paymentMethodName;
        private String contractDate;
        private Long totalPremium;
        private Long ConvertedPremium;
        private Long totalPremiumAlt;
        private Long TotalPremium2;
        private Long firstPremium;
        private Long Conversion;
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
        private String insuredName;
        private Long insured;
        private String insuredGender;
        private Long colUnnamed2;
        private Long Count;
        private Long conversionRate1;
        private Long conversionRate2;
        private Long commission;
        private Long colUnnamed3;
        private Long ContractPremium;
        private Long Premium;
        private String paymentMonth;
        private String DateValue;
        private String strategicProduct;
        private Long Amount2;
        private Long TotalPremiumUSD;
        private Long TotalPremiumUSD2;
        private Long firstPremiumUSD;
        private Long AmountUSD;
        private Long standardRate;
        private String AgentName2;
        private String collectionAgentCode;
        private String AgentStoreName2;
        private String AgentStoreCode2;
        private String channelName;
        private String paymentRefundTypeName;
        private String refundCategoryName;
        private Long refundCommission_2;
        private Long refundCommission_3;
        private String SMEmployeeNumber;
        private String SubBranchCodeEmployeeNumber;
        private String recruitEmployeeCode;
    }
}