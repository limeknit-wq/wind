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
@Table(name = "RAW_현대해상_자동차비례")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RawHyundaiMarineAutoBR.Id.class)
public class RawHyundaiMarineAutoBR {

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

    @Column(name = "FP코드", length = 30)
    private String fPCode;

    @Column(name = "FP명", length = 30)
    private String fPName;

    @Column(name = "대리점구분코드", length = 30)
    private String CategoryCode;

    @Column(name = "대리점구분명", length = 100)
    private String CategoryName;

    @Column(name = "상품코드", length = 30)
    private String productCode;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "처리구분코드", length = 10)
    private String processingCategoryCode;

    @Column(name = "처리구분명", length = 30)
    private String processingCategoryName;

    @Column(name = "계약자", length = 30)
    private String contractor;

    @Column(name = "차량번호", length = 30)
    private String vehicleNumber;

    @Column(name = "지역구분", length = 10)
    private String Category;

    @Column(name = "피보험자", length = 30)
    private String insured;

    @Column(name = "영수보험료")
    private Long Premium;

    @Column(name = "배서구분", length = 10)
    private String endorsementType;

    @Column(name = "수당적용보험료")
    private Long Premium2;

    @Column(name = "할인할증율", length = 10)
    private String Rate;

    @Column(name = "모집수당")
    private Long colUnnamed3;

    @Column(name = "수금수당")
    private Long colUnnamed4;

    @Column(name = "수당")
    private Long colUnnamed5;

    @Column(name = "실손보험료")
    private Long Premium3;

    @Column(name = "실손지급율", length = 10)
    private String PaymentRate;

    @Column(name = "실손수당")
    private Long colUnnamed6;

    @Column(name = "보장보험료")
    private Long Premium4;

    @Column(name = "보장수당")
    private Long colUnnamed7;

    @Column(name = "적립보험료")
    private Long accumulationPremium;

    @Column(name = "적립수당")
    private Long accumulation;

    @Column(name = "수납방법", length = 20)
    private String collection;

    @Column(name = "납입주기", length = 20)
    private String paymentCycle;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "차종", length = 20)
    private String colUnnamed8;

    @Column(name = "사업구분", length = 20)
    private String businessCategory;

    @Column(name = "감액", length = 20)
    private String colUnnamed9;

    @Column(name = "특인", length = 20)
    private String colUnnamed10;

    @Column(name = "가계성", length = 20)
    private String colUnnamed11;

    @Column(name = "수정율", length = 20)
    private String Rate2;

    @Column(name = "납입기간", length = 10)
    private String colUnnamed12;

    @Column(name = "만기일자", length = 10)
    private String maturityDate;

    @Column(name = "집중관리계약여부", length = 10)
    private String ManagementContractYn;

    @Column(name = "성과미지급", length = 10)
    private String performancePayment;

    @Column(name = "자동차공동인수", length = 10)
    private String auto;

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