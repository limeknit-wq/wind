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
@Table(name = "RAW2_하나생명_보유계약")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HanaLifeRetentionContract.Id.class)
public class Raw2HanaLifeRetentionContract {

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
    @Column(name = "수금팀", length = 50)
    private String Team;

    @jakarta.persistence.Id
    @Column(name = "수금사원명", length = 50)
    private String collectionEmployeeName;

    @jakarta.persistence.Id
    @Column(name = "수금사원번호", length = 10)
    private String collectionEmployeeNumber;

    @jakarta.persistence.Id
    @Column(name = "수금SM사원번호", length = 10)
    private String SMEmployeeNumber;

    @jakarta.persistence.Id
    @Column(name = "수금지점장코드", length = 10)
    private String SubBranchCodeCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 10)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 10)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "선지급구분코드", length = 50)
    private String advancePaymentCategoryCode;

    @jakarta.persistence.Id
    @Column(name = "초회보험료")
    private Long firstPremium;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "실납입액")
    private Long colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "납입기간")
    private Long colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "납입방법명", length = 50)
    private String paymentMethodName;

    @jakarta.persistence.Id
    @Column(name = "계약상태명", length = 50)
    private String contractStatusName;

    @jakarta.persistence.Id
    @Column(name = "해약구분명", length = 50)
    private String CategoryName;

    @jakarta.persistence.Id
    @Column(name = "지급일자", length = 10)
    private String paymentDate2;

    @jakarta.persistence.Id
    @Column(name = "입금상태명", length = 10)
    private String StatusName;

    @jakarta.persistence.Id
    @Column(name = "하이브리드선지급")
    private Long AdvancePayment;

    @jakarta.persistence.Id
    @Column(name = "하이브리드선지급잔여회수")
    private Long AdvancePayment2;

    @jakarta.persistence.Id
    @Column(name = "최종납입월도", length = 10)
    private String lastPaymentMonth;

    @jakarta.persistence.Id
    @Column(name = "입금일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "납입회수")
    private Long colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "월대체최종납입월도", length = 10)
    private String lastPaymentMonthAlt;

    @jakarta.persistence.Id
    @Column(name = "월대체회수")
    private Long colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "월대체신청상태", length = 10)
    private String ApplicationStatus;

    @jakarta.persistence.Id
    @Column(name = "월대체신청신청회수")
    private Long ApplicationApplication;

    @jakarta.persistence.Id
    @Column(name = "월대체신청적용회수")
    private Long Application;

    @jakarta.persistence.Id
    @Column(name = "본인모집계약여부", length = 10)
    private String SummaryYn;

    @jakarta.persistence.Id
    @Column(name = "저축성여부", length = 10)
    private String Yn;

    @jakarta.persistence.Id
    @Column(name = "특약별상품여부", length = 10)
    private String ByProductYn;

    @jakarta.persistence.Id
    @Column(name = "계약경과회차")
    private Long contractElapsedInstallment;

    @jakarta.persistence.Id
    @Column(name = "미유지회차")
    private Long MaintenanceInstallment;

    @jakarta.persistence.Id
    @Column(name = "계약변경_변경내용", length = 200)
    private String contractChange_ChangeContent;

    @jakarta.persistence.Id
    @Column(name = "계약변경_변경일자", length = 10)
    private String contractChange_ChangeDateValue;

    @jakarta.persistence.Id
    @Column(name = "부활처리일자", length = 10)
    private String ProcessDate;

    @jakarta.persistence.Id
    @Column(name = "부활회수")
    private Long colUnnamed5;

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
    @Column(name = "최초_MCP")
    private Long MCP;

    @jakarta.persistence.Id
    @Column(name = "최초_초년도환산성적")
    private Long YearConversion3;

    @jakarta.persistence.Id
    @Column(name = "최초_차년도환산성적")
    private Long YearConversion4;

    @jakarta.persistence.Id
    @Column(name = "모집사원번호", length = 10)
    private String recruitEmployeeNumber;

    @jakarta.persistence.Id
    @Column(name = "모집SM사원번호", length = 10)
    private String SMEmployeeNumber2;

    @jakarta.persistence.Id
    @Column(name = "모집지점장사원", length = 50)
    private String SubBranchCodeEmployee;

    @jakarta.persistence.Id
    @Column(name = "모집점포명", length = 100)
    private String StoreName;

    @jakarta.persistence.Id
    @Column(name = "모집점포코드", length = 10)
    private String StoreCode;

    @jakarta.persistence.Id
    @Column(name = "모집팀", length = 50)
    private String Team2;

    @jakarta.persistence.Id
    @Column(name = "교육SM사원번호", length = 50)
    private String educationSMEmployeeNumber;

    @jakarta.persistence.Id
    @Column(name = "모집사원신분코드", length = 50)
    private String recruitEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "수금사용인명", length = 50)
    private String AgentName;

    @jakarta.persistence.Id
    @Column(name = "수금사용인코드", length = 50)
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
    @Column(name = "모집사용인점포명", length = 50)
    private String AgentStoreName2;

    @jakarta.persistence.Id
    @Column(name = "모집사용인점포코드", length = 10)
    private String AgentStoreCode2;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String closing;
        private String channelName;
        private String SubBranchName;
        private String Team;
        private String collectionEmployeeName;
        private String collectionEmployeeNumber;
        private String SMEmployeeNumber;
        private String SubBranchCodeCode;
        private String policyNumber;
        private String productCode;
        private String productName;
        private String contractDate;
        private String advancePaymentCategoryCode;
        private Long firstPremium;
        private Long totalPremium;
        private Long colUnnamed;
        private Long colUnnamed2;
        private String paymentMethodName;
        private String contractStatusName;
        private String CategoryName;
        private String paymentDate2;
        private String StatusName;
        private Long AdvancePayment;
        private Long AdvancePayment2;
        private String lastPaymentMonth;
        private String DateValue;
        private Long colUnnamed3;
        private String lastPaymentMonthAlt;
        private Long colUnnamed4;
        private String ApplicationStatus;
        private Long ApplicationApplication;
        private Long Application;
        private String SummaryYn;
        private String Yn;
        private String ByProductYn;
        private Long contractElapsedInstallment;
        private Long MaintenanceInstallment;
        private String contractChange_ChangeContent;
        private String contractChange_ChangeDateValue;
        private String ProcessDate;
        private Long colUnnamed5;
        private Long ConvertedPremium;
        private Long YearConversion;
        private Long YearConversion2;
        private Long MCP;
        private Long YearConversion3;
        private Long YearConversion4;
        private String recruitEmployeeNumber;
        private String SMEmployeeNumber2;
        private String SubBranchCodeEmployee;
        private String StoreName;
        private String StoreCode;
        private String Team2;
        private String educationSMEmployeeNumber;
        private String recruitEmployeeCode;
        private String AgentName;
        private String collectionAgentCode;
        private String AgentStoreName;
        private String AgentStoreCode;
        private String AgentName2;
        private String recruitAgentCode;
        private String AgentStoreName2;
        private String AgentStoreCode2;
    }
}