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
@Table(name = "RAW_알리안츠생명_신계약")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RawAllianzLifeSContract.Id.class)
public class RawAllianzLifeSContract {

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

    @Column(name = "회차", length = 10)
    private String installment;

    @Column(name = "모집영업소명", length = 50)
    private String Name;

    @Column(name = "모집영업소코드", length = 20)
    private String Code;

    @Column(name = "모집설계사명", length = 50)
    private String Name2;

    @Column(name = "모집설계사코드", length = 20)
    private String Code2;

    @Column(name = "분점코드", length = 20)
    private String Code3;

    @Column(name = "분점명", length = 50)
    private String Name3;

    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "상태", length = 20)
    private String status;

    @Column(name = "주보종코드", length = 20)
    private String InsuranceTypeCode;

    @Column(name = "상품명", length = 50)
    private String productName;

    @Column(name = "납입방법코드", length = 20)
    private String paymentMethodCode;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "주계약보험금")
    private Long ContractInsurance;

    @Column(name = "DC1회")
    private Long dC1;

    @Column(name = "초년도환산성적")
    private Long YearConversion;

    @Column(name = "합계보험료")
    private Long totalPremium;

    @Column(name = "IMP")
    private Long imp;

    @Column(name = "ANP")
    private Long anp;

    @Column(name = "접수일자", length = 10)
    private String receptionDate;

    @Column(name = "수금방법코드", length = 10)
    private String collectionMethodCode;

    @Column(name = "수금방법", length = 10)
    private String collectionMethod;

    @Column(name = "보험기간_연기준", length = 10)
    private String insurancePeriod_Standard;

    @Column(name = "보험기간", length = 10)
    private String insurancePeriod;

    @Column(name = "보험기간연세구분", length = 10)
    private String insurancePeriodCategory;

    @Column(name = "납입기간", length = 10)
    private String colUnnamed;

    @Column(name = "납입기간연세구분", length = 10)
    private String Category;

    @Column(name = "계약자_성명", length = 50)
    private String contractor_Name;

    @Column(name = "계약자_ID", length = 20)
    private String contractor_ID;

    @Column(name = "피보험자_성명", length = 50)
    private String insured_Name;

    @Column(name = "피보험자_ID", length = 20)
    private String insured_ID;

    @Column(name = "선납횟수")
    private Integer colUnnamed2;

    @Column(name = "성과수수료")
    private Long performanceCommission;

    @Column(name = "상품분류", length = 50)
    private String productClassification;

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