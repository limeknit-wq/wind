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
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "계약_자동차신계약_현대해상")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractAutoSContractHyundaiMarine.Id.class)
public class ContractAutoSContractHyundaiMarine {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "영수일자", length = 8)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "입력일자", length = 8)
    private String DateValue2;

    @Column(name = "보험개시일자", length = 8)
    private String insuranceStartDate;

    @Column(name = "사용인명", length = 50)
    private String agentName;

    @Column(name = "사용인코드", length = 20)
    private String agentCode;

    @Column(name = "보종명", length = 100)
    private String insuranceTypeName;

    @Column(name = "보종코드", length = 20)
    private String insuranceTypeCode;

    @Column(name = "계약자명", length = 80)
    private String contractorName;

    @Column(name = "피보험자명", length = 80)
    private String insuredName;

    @Column(name = "차량번호", length = 30)
    private String vehicleNumber;

    @Column(name = "지역구분", length = 10)
    private String Category;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "공동인수보험료")
    private Long premiumAlt;

    @Column(name = "배서구분코드", length = 100)
    private String endorsementTypeCode;

    @Column(name = "계약구분", length = 30)
    private String contractType;

    @Column(name = "수납방법", length = 20)
    private String collection;

    @Column(name = "납입방법", length = 50)
    private String paymentMethod;

    @Column(name = "유입방법", length = 10)
    private String colUnnamed;

    @Column(name = "전가입사", length = 50)
    private String colUnnamed2;

    @Column(name = "할인할증", precision = 18, scale = 3)
    private BigDecimal colUnnamed3;

    @Column(name = "만기일자", length = 10)
    private String maturityDate;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String insuranceCompanyCode;
        private String policyNumber;
        private String DateValue;
        private Long serialNumber;
    }
}