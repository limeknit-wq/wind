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
@Table(name = "계약_자동차신계약_한화손보")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractAutoSContractHanwhaNonLife.Id.class)
public class ContractAutoSContractHanwhaNonLife {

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

    @Column(name = "사용인코드", length = 20)
    private String agentCode;

    @Column(name = "피보험자명", length = 80)
    private String insuredName;

    @Column(name = "차량번호", length = 30)
    private String vehicleNumber;

    @Column(name = "보험상품", length = 100)
    private String insuranceProduct;

    @Column(name = "플랜형", length = 100)
    private String colUnnamed;

    @Column(name = "마일리지특약", length = 100)
    private String colUnnamed2;

    @Column(name = "보험기간", length = 50)
    private String insurancePeriod;

    @Column(name = "표준율", precision = 18, scale = 1)
    private BigDecimal Rate;

    @Column(name = "발생구분", length = 50)
    private String Category;

    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "금종구분", length = 30)
    private String Category2;

    @Column(name = "자율여부", length = 30)
    private String RateYn;

    @Column(name = "가입구분", length = 30)
    private String Category3;

    @Column(name = "물건구분", length = 30)
    private String Category4;

    @Column(name = "비례소득")
    private Long colUnnamed3;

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