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
@Table(name = "RAW2_하나생명_부활")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HanaLifeBH.Id.class)
public class Raw2HanaLifeBH {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "마감월도", length = 10)
    private String closing;

    @jakarta.persistence.Id
    @Column(name = "채널명", length = 50)
    private String channelName;

    @jakarta.persistence.Id
    @Column(name = "수금지점명", length = 50)
    private String SubBranchName;

    @jakarta.persistence.Id
    @Column(name = "수금사원코드", length = 10)
    private String collectionEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "선지급구분명", length = 200)
    private String advancePaymentCategoryName;

    @jakarta.persistence.Id
    @Column(name = "저축성여부")
    private Integer Yn;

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
    @Column(name = "초년도환산성적")
    private Long YearConversion;

    @jakarta.persistence.Id
    @Column(name = "차년도환산성적")
    private Long YearConversion2;

    @jakarta.persistence.Id
    @Column(name = "가입금액")
    private Long Amount;

    @jakarta.persistence.Id
    @Column(name = "납입기간")
    private Integer colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 10)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 200)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "최종납입월도", length = 10)
    private String lastPaymentMonth;

    @jakarta.persistence.Id
    @Column(name = "납입회수")
    private Integer colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "부활처리일자", length = 10)
    private String ProcessDate;

    @jakarta.persistence.Id
    @Column(name = "부활납입회수")
    private Integer colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "부활수수료")
    private Long Commission;

    @jakarta.persistence.Id
    @Column(name = "기환수GA_모집1")
    private Long RefundGA_1;

    @jakarta.persistence.Id
    @Column(name = "기환수GA_모집2")
    private Long RefundGA_2;

    @jakarta.persistence.Id
    @Column(name = "기환수성과보너스")
    private Long RefundPerformanceBonus;

    @jakarta.persistence.Id
    @Column(name = "수금사용인명", length = 50)
    private String AgentName;

    @jakarta.persistence.Id
    @Column(name = "수금사용인코드", length = 10)
    private String collectionAgentCode;

    @jakarta.persistence.Id
    @Column(name = "수금사용인점포명", length = 100)
    private String AgentStoreName;

    @jakarta.persistence.Id
    @Column(name = "수금사용인점포코드", length = 10)
    private String AgentStoreCode;

    @jakarta.persistence.Id
    @Column(name = "모집사용인명", length = 50)
    private String AgentName2;

    @jakarta.persistence.Id
    @Column(name = "모집사용인코드", length = 10)
    private String recruitAgentCode;

    @jakarta.persistence.Id
    @Column(name = "모집사용인점포명", length = 100)
    private String AgentStoreName2;

    @jakarta.persistence.Id
    @Column(name = "모집사용인점포코드", length = 10)
    private String AgentStoreCode2;

    @jakarta.persistence.Id
    @Column(name = "사업단", length = 100)
    private String businessUnitCode;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String closing;
        private String channelName;
        private String SubBranchName;
        private String collectionEmployeeCode;
        private String advancePaymentCategoryName;
        private Integer Yn;
        private String policyNumber;
        private String paymentMethodName;
        private String contractDate;
        private Long totalPremium;
        private Long ConvertedPremium;
        private Long YearConversion;
        private Long YearConversion2;
        private Long Amount;
        private Integer colUnnamed;
        private String productCode;
        private String productName;
        private String lastPaymentMonth;
        private Integer colUnnamed2;
        private String ProcessDate;
        private Integer colUnnamed3;
        private Long Commission;
        private Long RefundGA_1;
        private Long RefundGA_2;
        private Long RefundPerformanceBonus;
        private String AgentName;
        private String collectionAgentCode;
        private String AgentStoreName;
        private String AgentStoreCode;
        private String AgentName2;
        private String recruitAgentCode;
        private String AgentStoreName2;
        private String AgentStoreCode2;
        private String businessUnitCode;
    }
}