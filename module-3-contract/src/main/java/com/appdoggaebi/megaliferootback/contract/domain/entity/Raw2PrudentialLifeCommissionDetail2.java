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
@Table(name = "RAW2_푸르덴셜생명_수수료내역")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2PrudentialLifeCommissionDetail2.Id.class)
public class Raw2PrudentialLifeCommissionDetail2 {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "수금자코드", length = 50)
    private String collectorCode;

    @jakarta.persistence.Id
    @Column(name = "수금자명", length = 50)
    private String collectorName;

    @jakarta.persistence.Id
    @Column(name = "모집자코드", length = 50)
    private String recruiterCode;

    @jakarta.persistence.Id
    @Column(name = "모집자명", length = 50)
    private String recruiterName;

    @jakarta.persistence.Id
    @Column(name = "GA코드", length = 50)
    private String gACode;

    @jakarta.persistence.Id
    @Column(name = "GA지점명", length = 50)
    private String gASubBranchName;

    @jakarta.persistence.Id
    @Column(name = "청약일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "성립일자", length = 10)
    private String DateValue2;

    @jakarta.persistence.Id
    @Column(name = "부활일자", length = 10)
    private String DateValue3;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "피보험자명", length = 50)
    private String insuredName;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 50)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "납입기간", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "납입보험료")
    private Long paidPremium;

    @jakarta.persistence.Id
    @Column(name = "특약보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "응당회차")
    private Integer Installment;

    @jakarta.persistence.Id
    @Column(name = "실입금회차")
    private Integer Installment2;

    @jakarta.persistence.Id
    @Column(name = "월납환산보험료")
    private Long ConvertedPremium;

    @jakarta.persistence.Id
    @Column(name = "BC")
    private Long bc;

    @jakarta.persistence.Id
    @Column(name = "당월NBC")
    private Long currentMonthNBC;

    @jakarta.persistence.Id
    @Column(name = "환산_초년도")
    private Long conversion_Year;

    @jakarta.persistence.Id
    @Column(name = "환산_2차년도")
    private Long conversion_2Year;

    @jakarta.persistence.Id
    @Column(name = "환산_3차년도")
    private Long conversion_3Year;

    @jakarta.persistence.Id
    @Column(name = "환산_4차년도")
    private Long conversion_4Year;

    @jakarta.persistence.Id
    @Column(name = "환산_계약유지")
    private Long conversion_ContractMaintenance;

    @jakarta.persistence.Id
    @Column(name = "분급커미션")
    private Long colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "선지급회차")
    private Integer advancePaymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "수수료_초년도")
    private Long commission_Year;

    @jakarta.persistence.Id
    @Column(name = "수수료_2차년도")
    private Long commission_2Year;

    @jakarta.persistence.Id
    @Column(name = "수수료_3차년도")
    private Long commission_3Year;

    @jakarta.persistence.Id
    @Column(name = "수수료_4차년도")
    private Long commission_4Year;

    @jakarta.persistence.Id
    @Column(name = "장기수수료")
    private Long Commission;

    @jakarta.persistence.Id
    @Column(name = "계약유지")
    private Long contractMaintenance;

    @jakarta.persistence.Id
    @Column(name = "장기유지보너스")
    private Long longTermMaintenanceBonus;

    @jakarta.persistence.Id
    @Column(name = "건강특약특별보너스")
    private Long By;

    @jakarta.persistence.Id
    @Column(name = "PB")
    private Long pb;

    @jakarta.persistence.Id
    @Column(name = "PI")
    private Long pi;

    @jakarta.persistence.Id
    @Column(name = "OA")
    private Long oa;

    @jakarta.persistence.Id
    @Column(name = "LTPI")
    private Long ltpi;

    @jakarta.persistence.Id
    @Column(name = "당월수수료")
    private Long currentMonthCommission;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 100)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "FYC")
    private Long fyc;

    @jakarta.persistence.Id
    @Column(name = "RC2차년")
    private Long rc2;

    @jakarta.persistence.Id
    @Column(name = "RC3차년")
    private Long rc3;

    @jakarta.persistence.Id
    @Column(name = "계약모집")
    private Long contract;

    @jakarta.persistence.Id
    @Column(name = "계약서비스")
    private Long contract2;

    @jakarta.persistence.Id
    @Column(name = "주계약보험료")
    private Long ContractPremium;

    @jakarta.persistence.Id
    @Column(name = "Flat커미션")
    private Long flat;

    @jakarta.persistence.Id
    @Column(name = "상품보종", length = 50)
    private String productInsuranceType;

    @jakarta.persistence.Id
    @Column(name = "임시1", length = 50)
    private String temp1;

    @jakarta.persistence.Id
    @Column(name = "임시2", length = 50)
    private String temp2;

    @jakarta.persistence.Id
    @Column(name = "임시3", length = 50)
    private String temp3;

    @jakarta.persistence.Id
    @Column(name = "임시4", length = 50)
    private String temp4;

    @jakarta.persistence.Id
    @Column(name = "임시5", length = 50)
    private String temp5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String collectorCode;
        private String collectorName;
        private String recruiterCode;
        private String recruiterName;
        private String gACode;
        private String gASubBranchName;
        private String DateValue;
        private String DateValue2;
        private String DateValue3;
        private String contractorName;
        private String insuredName;
        private String contractStatus;
        private String productCode;
        private String productName;
        private String paymentCycle;
        private String colUnnamed;
        private Long paidPremium;
        private Long Premium;
        private Integer Installment;
        private Integer Installment2;
        private Long ConvertedPremium;
        private Long bc;
        private Long currentMonthNBC;
        private Long conversion_Year;
        private Long conversion_2Year;
        private Long conversion_3Year;
        private Long conversion_4Year;
        private Long conversion_ContractMaintenance;
        private Long colUnnamed2;
        private Integer advancePaymentInstallment;
        private Long commission_Year;
        private Long commission_2Year;
        private Long commission_3Year;
        private Long commission_4Year;
        private Long Commission;
        private Long contractMaintenance;
        private Long longTermMaintenanceBonus;
        private Long By;
        private Long pb;
        private Long pi;
        private Long oa;
        private Long ltpi;
        private Long currentMonthCommission;
        private String subBranchCode;
        private Long fyc;
        private Long rc2;
        private Long rc3;
        private Long contract;
        private Long contract2;
        private Long ContractPremium;
        private Long flat;
        private String productInsuranceType;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}