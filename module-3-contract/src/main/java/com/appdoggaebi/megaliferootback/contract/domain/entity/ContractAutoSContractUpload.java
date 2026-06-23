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
@Table(name = "계약_자동차신계약업로드")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractAutoSContractUpload.Id.class)
public class ContractAutoSContractUpload {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "영수일자", length = 8)
    private String DateValue;

    @Column(name = "처리일자", length = 8)
    private String processDate;

    @Column(name = "보험개시일자", length = 8)
    private String insuranceStartDate;

    @Column(name = "보험종기일자", length = 8)
    private String insuranceEndDate;

    @Column(name = "상품코드", length = 20)
    private String productCode;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "나눔특약", length = 20)
    private String colUnnamed;

    @Column(name = "물건구분", length = 30)
    private String objectCategory;

    @Column(name = "피보험자", length = 80)
    private String insured;

    @Column(name = "피보험자주민번호", length = 15)
    private String insuredResidentNumber;

    @Column(name = "계약자", length = 80)
    private String contractor;

    @Column(name = "계약자주민번호", length = 15)
    private String contractorResidentNumber;

    @Column(name = "차량번호", length = 30)
    private String vehicleNumber;

    @Column(name = "차량종류", length = 20)
    private String vehicleType;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "책임보험료")
    private Long premiumAlt;

    @Column(name = "임의보험료")
    private Long Premium2;

    @Column(name = "비례수수료")
    private Long Commission;

    @Column(name = "성과수수료")
    private Long performanceCommission;

    @Column(name = "수수료합계")
    private Long commissionTotal;

    @Column(name = "마일리지", length = 100)
    private String colUnnamed2;

    @Column(name = "배서구분코드", length = 100)
    private String endorsementTypeCode;

    @Column(name = "배서구분", length = 30)
    private String endorsementType;

    @Column(name = "계약구분", length = 50)
    private String contractType;

    @Column(name = "세부구분", length = 100)
    private String Category2;

    @Column(name = "인수구분", length = 30)
    private String Category3;

    @Column(name = "수수료차등", length = 20)
    private String commissionDifferential;

    @Column(name = "결제방법", length = 30)
    private String colUnnamed3;

    @Column(name = "납입방법", length = 30)
    private String paymentMethod;

    @Column(name = "영수구분", length = 30)
    private String Category4;

    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @Column(name = "전보험사명", length = 50)
    private String InsuranceCompanyName;

    @Column(name = "할인할증", precision = 18, scale = 3)
    private BigDecimal colUnnamed4;

    @Column(name = "모집사용인코드", length = 20)
    private String recruitAgentCode;

    @Column(name = "모집사원코드", length = 10)
    private String recruitEmployeeCode;

    @Column(name = "처리구분", length = 10)
    private String processingCategory;

    @Column(name = "처리사유", length = 500)
    private String processing;

    @Column(name = "구분", length = 10)
    private String category;

    @Column(name = "배서여부", length = 1)
    private String endorsementYn;

    @Column(name = "계속보험료여부", length = 1)
    private String PremiumYn;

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
        private Long serialNumber;
    }
}