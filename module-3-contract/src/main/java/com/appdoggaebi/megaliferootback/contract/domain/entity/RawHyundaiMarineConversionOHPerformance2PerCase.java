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
@Table(name = "RAW_현대해상_환산유효실적건별")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RawHyundaiMarineConversionOHPerformance2PerCase.Id.class)
public class RawHyundaiMarineConversionOHPerformance2PerCase {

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

    @Column(name = "개시일", length = 10)
    private String colUnnamed;

    @Column(name = "영수일", length = 10)
    private String colUnnamed2;

    @Column(name = "대리점구분코드", length = 30)
    private String CategoryCode;

    @Column(name = "대리점구분명", length = 100)
    private String CategoryName;

    @Column(name = "FP코드", length = 30)
    private String fPCode;

    @Column(name = "FP명", length = 30)
    private String fPName;

    @Column(name = "보종코드", length = 30)
    private String insuranceTypeCode;

    @Column(name = "보종명", length = 200)
    private String insuranceTypeName;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "배서구분", length = 10)
    private String endorsementType;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "납방", length = 20)
    private String colUnnamed3;

    @Column(name = "계약자", length = 30)
    private String contractor;

    @Column(name = "영수보험료")
    private Long Premium;

    @Column(name = "수정율", length = 20)
    private String Rate;

    @Column(name = "환산실적")
    private Long conversionPerformance2;

    @Column(name = "실손보험료")
    private Long Premium2;

    @Column(name = "실손환산")
    private Long Conversion;

    @Column(name = "보장보험료")
    private Long Premium3;

    @Column(name = "보장환산")
    private Long Conversion2;

    @Column(name = "적립보험료")
    private Long accumulationPremium;

    @Column(name = "적립환산")
    private Long accumulationConversion;

    @Column(name = "제외보험료")
    private Long Premium4;

    @Column(name = "지역구분", length = 10)
    private String Category;

    @Column(name = "집금이관구분", length = 10)
    private String Category2;

    @Column(name = "사업구분", length = 20)
    private String businessCategory;

    @Column(name = "전략보종", length = 20)
    private String InsuranceType;

    @Column(name = "비고", length = 10)
    private String remarks;

    @Column(name = "플랜", length = 50)
    private String colUnnamed4;

    @Column(name = "출생예정월", length = 10)
    private String colUnnamed5;

    @Column(name = "출생후보험료")
    private Long Premium5;

    @Column(name = "출생후환산")
    private Long Conversion3;

    @Column(name = "출생후보장보험료")
    private Long Premium6;

    @Column(name = "출생후보장환산")
    private Long Conversion4;

    @Column(name = "출생후적립보험료")
    private Long accumulationPremiumAlt;

    @Column(name = "출생후적립환산")
    private Long accumulationConversionAlt;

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