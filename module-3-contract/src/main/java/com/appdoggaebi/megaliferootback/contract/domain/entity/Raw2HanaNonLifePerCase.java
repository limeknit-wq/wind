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
@Table(name = "RAW2_하나손보_건별")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HanaNonLifePerCase.Id.class)
public class Raw2HanaNonLifePerCase {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "처리일자", length = 10)
    private String processDate;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "상태", length = 50)
    private String status;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 300)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 100)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "소속", length = 200)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "취급자코드", length = 50)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "취급자명", length = 100)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "사용인코드", length = 50)
    private String agentCode;

    @jakarta.persistence.Id
    @Column(name = "사용인명", length = 100)
    private String agentName;

    @jakarta.persistence.Id
    @Column(name = "가입유형", length = 50)
    private String Type;

    @jakarta.persistence.Id
    @Column(name = "종형", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "보험기간", length = 10)
    private String insurancePeriod;

    @jakarta.persistence.Id
    @Column(name = "납입기간", length = 10)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 10)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "경과회차")
    private Integer elapsedInstallment;

    @jakarta.persistence.Id
    @Column(name = "최종회차")
    private Integer Installment;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 100)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "피보험자명", length = 100)
    private String insuredName;

    @jakarta.persistence.Id
    @Column(name = "피보험자연령", length = 30)
    private String insured;

    @jakarta.persistence.Id
    @Column(name = "영업보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "영수보험료")
    private Long Premium2;

    @jakarta.persistence.Id
    @Column(name = "보장보험료")
    private Long Premium3;

    @jakarta.persistence.Id
    @Column(name = "적립보험료")
    private Long accumulationPremium;

    @jakarta.persistence.Id
    @Column(name = "보장보험료_할인")
    private Long Premium4;

    @jakarta.persistence.Id
    @Column(name = "적립보험료_할인")
    private Long accumulationPremium2;

    @jakarta.persistence.Id
    @Column(name = "갱신보험료")
    private Long Premium5;

    @jakarta.persistence.Id
    @Column(name = "월납환산보험료")
    private Long ConvertedPremium;

    @jakarta.persistence.Id
    @Column(name = "수정보험료")
    private Long modifiedPremium;

    @jakarta.persistence.Id
    @Column(name = "기본수수료_본인")
    private Long Commission;

    @jakarta.persistence.Id
    @Column(name = "기본수수료_기타")
    private Long Commission_Etc;

    @jakarta.persistence.Id
    @Column(name = "성과수수료")
    private Long performanceCommission;

    @jakarta.persistence.Id
    @Column(name = "직책수수료")
    private Long Commission2;

    @jakarta.persistence.Id
    @Column(name = "신계약수수료")
    private Long ContractCommission;

    @jakarta.persistence.Id
    @Column(name = "계약관리수수료")
    private Long contractManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "정착지원수수료")
    private Long Commission3;

    @jakarta.persistence.Id
    @Column(name = "정착보장수수료")
    private Long Commission4;

    @jakarta.persistence.Id
    @Column(name = "교통수수료")
    private Long Commission5;

    @jakarta.persistence.Id
    @Column(name = "최저보장수수료")
    private Long Commission6;

    @jakarta.persistence.Id
    @Column(name = "특별장려수수료")
    private Long ByCommission;

    @jakarta.persistence.Id
    @Column(name = "경조수수료")
    private Long Commission7;

    @jakarta.persistence.Id
    @Column(name = "보장수수료")
    private Long Commission8;

    @jakarta.persistence.Id
    @Column(name = "적립수수료")
    private Long accumulationCommission;

    @jakarta.persistence.Id
    @Column(name = "갱신수수료")
    private Long Commission9;

    @jakarta.persistence.Id
    @Column(name = "수금수수료")
    private Long collectionCommission;

    @jakarta.persistence.Id
    @Column(name = "고능률정착지원수수료")
    private Long Commission10;

    @jakarta.persistence.Id
    @Column(name = "위촉도입인센티브수수료")
    private Long commission2Commission;

    @jakarta.persistence.Id
    @Column(name = "고능률인센티브수수료")
    private Long Commission11;

    @jakarta.persistence.Id
    @Column(name = "자격취득수수료")
    private Long qualificationAcquisitionCommission;

    @jakarta.persistence.Id
    @Column(name = "수수료합계")
    private Long commissionTotal;

    @jakarta.persistence.Id
    @Column(name = "타스크ID", length = 30)
    private String ID;

    @jakarta.persistence.Id
    @Column(name = "임직원추천", length = 30)
    private String colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "TheK추천", length = 30)
    private String theK;

    @jakarta.persistence.Id
    @Column(name = "제외여부", length = 30)
    private String Yn;

    @jakarta.persistence.Id
    @Column(name = "취급자변경", length = 50)
    private String Change;

    @jakarta.persistence.Id
    @Column(name = "최초취급자", length = 50)
    private String colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "비고", length = 200)
    private String remarks;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String processDate;
        private String contractDate;
        private String status;
        private String productName;
        private String productCode;
        private String colUnnamed;
        private String Code;
        private String Name;
        private String agentCode;
        private String agentName;
        private String Type;
        private String colUnnamed2;
        private String contractStatus;
        private String insurancePeriod;
        private String colUnnamed3;
        private String paymentCycle;
        private Integer paymentInstallment;
        private Integer elapsedInstallment;
        private Integer Installment;
        private String contractorName;
        private String insuredName;
        private String insured;
        private Long Premium;
        private Long Premium2;
        private Long Premium3;
        private Long accumulationPremium;
        private Long Premium4;
        private Long accumulationPremium2;
        private Long Premium5;
        private Long ConvertedPremium;
        private Long modifiedPremium;
        private Long Commission;
        private Long Commission_Etc;
        private Long performanceCommission;
        private Long Commission2;
        private Long ContractCommission;
        private Long contractManagementCommission;
        private Long Commission3;
        private Long Commission4;
        private Long Commission5;
        private Long Commission6;
        private Long ByCommission;
        private Long Commission7;
        private Long Commission8;
        private Long accumulationCommission;
        private Long Commission9;
        private Long collectionCommission;
        private Long Commission10;
        private Long commission2Commission;
        private Long Commission11;
        private Long qualificationAcquisitionCommission;
        private Long commissionTotal;
        private String ID;
        private String colUnnamed4;
        private String theK;
        private String Yn;
        private String Change;
        private String colUnnamed5;
        private String remarks;
    }
}