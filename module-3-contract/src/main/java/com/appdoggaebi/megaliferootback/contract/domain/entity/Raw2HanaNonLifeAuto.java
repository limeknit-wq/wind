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

@Entity
@Table(name = "RAW2_하나손보_자동차")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HanaNonLifeAuto.Id.class)
public class Raw2HanaNonLifeAuto {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "마감년월", length = 10)
    private String closingMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "보험시기", length = 50)
    private String insurance;

    @jakarta.persistence.Id
    @Column(name = "영수일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "판매상품코드", length = 50)
    private String salesProductCode;

    @jakarta.persistence.Id
    @Column(name = "판매상품명", length = 300)
    private String salesProductName;

    @jakarta.persistence.Id
    @Column(name = "소속", length = 100)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "취급자코드", length = 50)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "취급자", length = 100)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "대리점설계사코드", length = 50)
    private String Code2;

    @jakarta.persistence.Id
    @Column(name = "대리점설계사명", length = 100)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 100)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "적용보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "지급율", precision = 10, scale = 4)
    private BigDecimal paymentRate;

    @jakarta.persistence.Id
    @Column(name = "지급금액")
    private Long paymentAmount2;

    @jakarta.persistence.Id
    @Column(name = "용도구분코드", length = 50)
    private String CategoryCode;

    @jakarta.persistence.Id
    @Column(name = "용도구분", length = 50)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "공동물건구분코드", length = 50)
    private String CategoryCode2;

    @jakarta.persistence.Id
    @Column(name = "공동물건구분", length = 50)
    private String Category2;

    @jakarta.persistence.Id
    @Column(name = "신규타사구분", length = 50)
    private String Category3;

    @jakarta.persistence.Id
    @Column(name = "단기계약여부", length = 50)
    private String ContractYn;

    @jakarta.persistence.Id
    @Column(name = "납입주기코드", length = 50)
    private String paymentCycleCode;

    @jakarta.persistence.Id
    @Column(name = "납입주기명", length = 50)
    private String paymentCycleName;

    @jakarta.persistence.Id
    @Column(name = "배서명", length = 50)
    private String endorsementName;

    @jakarta.persistence.Id
    @Column(name = "자동차건별수수료ID", length = 50)
    private String autoPerCaseCommissionID;

    @jakarta.persistence.Id
    @Column(name = "사업단", length = 50)
    private String businessUnitCode;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String closingMonth;
        private String policyNumber;
        private String insurance;
        private String DateValue;
        private String contractStatus;
        private String salesProductCode;
        private String salesProductName;
        private String colUnnamed;
        private String Code;
        private String colUnnamed2;
        private String Code2;
        private String Name;
        private String contractorName;
        private Long Premium;
        private BigDecimal paymentRate;
        private Long paymentAmount2;
        private String CategoryCode;
        private String Category;
        private String CategoryCode2;
        private String Category2;
        private String Category3;
        private String ContractYn;
        private String paymentCycleCode;
        private String paymentCycleName;
        private String endorsementName;
        private String autoPerCaseCommissionID;
        private String businessUnitCode;
    }
}