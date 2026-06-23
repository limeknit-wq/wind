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
import java.time.LocalDateTime;

@Entity
@Table(name = "RAW_더케이손보_증번별")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RawTheKNonLifePolicyNumberBy.Id.class)
public class RawTheKNonLifePolicyNumberBy {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "계약관리자", length = 10)
    private String contractManager;

    @Column(name = "모집사원코드_검증", length = 10)
    private String recruitEmployeeCode;

    @Column(name = "모집사원명_검증", length = 40)
    private String recruitEmployeeName;

    @Column(name = "모집사원점포코드_검증", length = 10)
    private String recruitEmployeeStoreCode;

    @Column(name = "모집사원점포명_검증", length = 100)
    private String recruitEmployeeStoreName;

    @Column(name = "수금사원코드_검증", length = 10)
    private String collectionEmployeeCode;

    @Column(name = "수금사원명_검증", length = 40)
    private String collectionEmployeeName;

    @Column(name = "수금사원점포코드_검증", length = 10)
    private String collectionEmployeeStoreCode;

    @Column(name = "수금사원점포명_검증", length = 100)
    private String collectionEmployeeStoreName;

    @Column(name = "계약구분정보", length = 20)
    private String contractTypeInfo;

    @Column(name = "계약상세정보", length = 100)
    private String contractDetailInfo;

    @Column(name = "사용인코드", length = 20)
    private String agentCode;

    @Column(name = "원장일련번호", length = 10)
    private String serialNumberAlt;

    @Column(name = "처리일자", length = 10)
    private String processDate;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "상태", length = 50)
    private String status;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "상품코드", length = 20)
    private String productCode;

    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "소속", length = 50)
    private String colUnnamed;

    @Column(name = "취급자코드", length = 20)
    private String Code;

    @Column(name = "취급자명", length = 50)
    private String Name;

    @Column(name = "사용인명", length = 50)
    private String agentName;

    @Column(name = "가입유형", length = 50)
    private String Type;

    @Column(name = "종형", length = 10)
    private String colUnnamed2;

    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @Column(name = "보험기간", length = 10)
    private String insurancePeriod;

    @Column(name = "납입기간", length = 10)
    private String colUnnamed3;

    @Column(name = "납입주기", length = 10)
    private String paymentCycle;

    @Column(name = "회차", length = 10)
    private String installment;

    @Column(name = "경과회차", length = 10)
    private String elapsedInstallment;

    @Column(name = "최종회차", length = 10)
    private String finalInstallment;

    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @Column(name = "피보험자명", length = 50)
    private String insuredName;

    @Column(name = "피보험자연령", length = 10)
    private String insured;

    @Column(name = "영업보험료")
    private Long Premium;

    @Column(name = "영수보험료")
    private Long Premium2;

    @Column(name = "보장보험료")
    private Long Premium3;

    @Column(name = "적립보험료")
    private Long accumulationPremium;

    @Column(name = "갱신보험료")
    private Long Premium4;

    @Column(name = "월납환산보험료")
    private Long ConvertedPremium;

    @Column(name = "신계약수수료")
    private Long ContractCommission;

    @Column(name = "계약관리수수료")
    private Long contractManagementCommission;

    @Column(name = "보장수수료")
    private Long Commission;

    @Column(name = "적립수수료")
    private Long accumulationCommission;

    @Column(name = "갱신수수료")
    private Long Commission2;

    @Column(name = "수금수수료")
    private Long collectionCommission;

    @Column(name = "수수료합계")
    private Long commissionTotal;

    @Column(name = "시책율", length = 10)
    private String Rate;

    @Column(name = "시책금")
    private Long colUnnamed4;

    @Column(name = "합계")
    private Long total;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "등록자", length = 10)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정자", length = 10)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String storeCode;
        private Long serialNumber;
    }
}