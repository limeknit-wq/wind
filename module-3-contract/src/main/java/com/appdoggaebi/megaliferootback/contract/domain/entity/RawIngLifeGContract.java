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
@Table(name = "RAW_ING생명_기계약")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RawIngLifeGContract.Id.class)
public class RawIngLifeGContract {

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

    @Column(name = "원장지점", length = 50)
    private String SubBranchCode;

    @Column(name = "수금FC코드", length = 20)
    private String FCCode;

    @Column(name = "수금FC", length = 30)
    private String FC;

    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "계약자", length = 50)
    private String contractor;

    @Column(name = "피보험자", length = 50)
    private String insured;

    @Column(name = "상품코드", length = 100)
    private String productCode;

    @Column(name = "상품", length = 100)
    private String product;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "유지년월", length = 10)
    private String maintenance;

    @Column(name = "유지일자", length = 10)
    private String maintenanceDateValue;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "납입주기", length = 20)
    private String paymentCycle;

    @Column(name = "계약상태", length = 20)
    private String contractStatus;

    @Column(name = "납입상태", length = 10)
    private String Status;

    @Column(name = "연체여부", length = 1)
    private String overdueYn;

    @Column(name = "수금방법", length = 20)
    private String collectionMethod;

    @Column(name = "이체일", length = 2)
    private String transfer2;

    @Column(name = "보험료")
    private Long premium;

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