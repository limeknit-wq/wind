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
@Table(name = "RAW2_하나생명_증번항목별")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HanaLifePolicyNumberItemBy.Id.class)
public class Raw2HanaLifePolicyNumberItemBy {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "급여월도", length = 10)
    private String salary;

    @jakarta.persistence.Id
    @Column(name = "마감월도", length = 10)
    private String closing;

    @jakarta.persistence.Id
    @Column(name = "모집월도", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "수금제휴사명", length = 50)
    private String PartnerCompanyName;

    @jakarta.persistence.Id
    @Column(name = "수금제휴사코드", length = 50)
    private String PartnerCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증번", length = 10)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "저축성상품여부", length = 20)
    private String ProductYn;

    @jakarta.persistence.Id
    @Column(name = "납입방법명", length = 50)
    private String paymentMethodName;

    @jakarta.persistence.Id
    @Column(name = "보험료")
    private Long premium;

    @jakarta.persistence.Id
    @Column(name = "MCP")
    private Long mcp;

    @jakarta.persistence.Id
    @Column(name = "경과회차")
    private Integer elapsedInstallment;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "최종납입월", length = 10)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "입금일자", length = 10)
    private String DateValue;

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
    @Column(name = "납입기간", length = 10)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 30)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "성과보너스")
    private Long performanceBonus;

    @jakarta.persistence.Id
    @Column(name = "일시납수수료")
    private Long Commission;

    @jakarta.persistence.Id
    @Column(name = "모집수수료1")
    private Long Commission1;

    @jakarta.persistence.Id
    @Column(name = "모집수수료2")
    private Long recruitCommission2;

    @jakarta.persistence.Id
    @Column(name = "계약관리수수료")
    private Long contractManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "장기유지보너스")
    private Long longTermMaintenanceBonus;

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
    @Column(name = "모집제휴사", length = 50)
    private String PartnerCompany;

    @jakarta.persistence.Id
    @Column(name = "모집제휴사코드", length = 50)
    private String PartnerCompanyCode2;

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
    @Column(name = "도입지점장사원번호", length = 10)
    private String SubBranchCodeEmployeeNumber;

    @jakarta.persistence.Id
    @Column(name = "도입SM사원번호", length = 10)
    private String SMEmployeeNumber;

    @jakarta.persistence.Id
    @Column(name = "도입사원번호", length = 10)
    private String EmployeeNumber;

    @jakarta.persistence.Id
    @Column(name = "설계사번호", length = 10)
    private String Number;

    @jakarta.persistence.Id
    @Column(name = "설계사명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "위촉일자", length = 10)
    private String commissionDate;

    @jakarta.persistence.Id
    @Column(name = "위촉차월")
    private Long commission2;

    @jakarta.persistence.Id
    @Column(name = "해촉일자", length = 10)
    private String dismissalDate;

    @jakarta.persistence.Id
    @Column(name = "설계사초년도환산성적")
    private Long YearConversion3;

    @jakarta.persistence.Id
    @Column(name = "설계사차년도환산성적")
    private Long YearConversion4;

    @jakarta.persistence.Id
    @Column(name = "GA모집1")
    private Long gA1;

    @jakarta.persistence.Id
    @Column(name = "GA모집2")
    private Long gA2;

    @jakarta.persistence.Id
    @Column(name = "수수료_07")
    private Long commission_07;

    @jakarta.persistence.Id
    @Column(name = "수수료_08")
    private Long commission_08;

    @jakarta.persistence.Id
    @Column(name = "수수료_09")
    private Long commission_09;

    @jakarta.persistence.Id
    @Column(name = "수수료_10")
    private Long commission_10;

    @jakarta.persistence.Id
    @Column(name = "수수료_11")
    private Long commission_11;

    @jakarta.persistence.Id
    @Column(name = "수수료_12")
    private Long commission_12;

    @jakarta.persistence.Id
    @Column(name = "수수료_13")
    private Long commission_13;

    @jakarta.persistence.Id
    @Column(name = "수수료_14")
    private Long commission_14;

    @jakarta.persistence.Id
    @Column(name = "수수료_15")
    private Long commission_15;

    @jakarta.persistence.Id
    @Column(name = "보증보험증권번호", length = 10)
    private String guaranteeInsurancePolicyNumber;

    @jakarta.persistence.Id
    @Column(name = "예금질권계좌번호", length = 50)
    private String AccountNumber;

    @jakarta.persistence.Id
    @Column(name = "수수료적립월", length = 10)
    private String commissionAccumulation;

    @jakarta.persistence.Id
    @Column(name = "증액_보증보험증권번호", length = 10)
    private String guaranteeInsurancePolicyNumberAlt;

    @jakarta.persistence.Id
    @Column(name = "증액_예금질권계좌번호", length = 50)
    private String AccountNumber2;

    @jakarta.persistence.Id
    @Column(name = "증액_수수료적립월", length = 10)
    private String commissionAccumulationAlt;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String salary;
        private String closing;
        private String colUnnamed;
        private String PartnerCompanyName;
        private String PartnerCompanyCode;
        private String policyNumber;
        private String contractDate;
        private String ProductYn;
        private String paymentMethodName;
        private Long premium;
        private Long mcp;
        private Integer elapsedInstallment;
        private Integer paymentInstallment;
        private String colUnnamed2;
        private String DateValue;
        private Long Conversion;
        private Long YearConversion;
        private Long YearConversion2;
        private String colUnnamed3;
        private String productCode;
        private String productName;
        private Long performanceBonus;
        private Long Commission;
        private Long Commission1;
        private Long recruitCommission2;
        private Long contractManagementCommission;
        private Long longTermMaintenanceBonus;
        private String AgentName;
        private String collectionAgentCode;
        private String AgentStoreName;
        private String AgentStoreCode;
        private String PartnerCompany;
        private String PartnerCompanyCode2;
        private String AgentName2;
        private String recruitAgentCode;
        private String AgentStoreName2;
        private String AgentStoreCode2;
        private String SubBranchCodeEmployeeNumber;
        private String SMEmployeeNumber;
        private String EmployeeNumber;
        private String Number;
        private String Name;
        private String commissionDate;
        private Long commission2;
        private String dismissalDate;
        private Long YearConversion3;
        private Long YearConversion4;
        private Long gA1;
        private Long gA2;
        private Long commission_07;
        private Long commission_08;
        private Long commission_09;
        private Long commission_10;
        private Long commission_11;
        private Long commission_12;
        private Long commission_13;
        private Long commission_14;
        private Long commission_15;
        private String guaranteeInsurancePolicyNumber;
        private String AccountNumber;
        private String commissionAccumulation;
        private String guaranteeInsurancePolicyNumberAlt;
        private String AccountNumber2;
        private String commissionAccumulationAlt;
    }
}