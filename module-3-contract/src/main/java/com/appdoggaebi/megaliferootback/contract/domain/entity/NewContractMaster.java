package com.appdoggaebi.megaliferootback.contract.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.IdClass;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.math.BigDecimal;

@Entity
@Table(name = "신계약마스터")
@IdClass(NewContractMaster.Id.class)
@Getter
@NoArgsConstructor
public class NewContractMaster {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 20)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "접수상태", length = 20)
    private String receptionStatus;

    @Column(name = "모집인사용인코드", length = 20)
    private String recruitUserCode;

    @Column(name = "모집인사원코드", length = 20)
    private String recruitEmployeeCode;

    @Column(name = "모집인사원명", length = 50)
    private String recruitEmployeeName;

    @Column(name = "수금인사용인코드", length = 20)
    private String collectionUserCode;

    @Column(name = "원보험료")
    private BigDecimal originalPremium;

    @Column(name = "실납입보험료")
    private BigDecimal actualPaidPremium;

    @Column(name = "월납P")
    private BigDecimal monthlyPremium;

    @Column(name = "월납환산P")
    private BigDecimal monthlyConvertedPremium;

    @Column(name = "환산P_1차년도")
    private BigDecimal convertedP1stYear;

    @Column(name = "환산P_2차년도")
    private BigDecimal convertedP2ndYear;

    @Column(name = "환산P_3차년도")
    private BigDecimal convertedP3rdYear;

    @Column(name = "보험사환산P_1차년도")
    private BigDecimal insurerConvertedP1stYear;

    @Column(name = "MC_1차년도")
    private BigDecimal mc1stYear;

    @Column(name = "보험가입금액")
    private BigDecimal insuranceAmount;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "보험사상품코드", length = 50)
    private String insuranceProductCode;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "보종코드", length = 20)
    private String insuranceTypeCode;

    @Column(name = "보종상세", length = 50)
    private String insuranceTypeDetail;

    @Column(name = "납입기간", length = 10)
    private String paymentPeriod;

    @Column(name = "보험기간", length = 10)
    private String insurancePeriod;

    @Column(name = "납입방법", length = 10)
    private String paymentMethod;

    @Column(name = "수금방법", length = 10)
    private String collectionMethod;

    @Column(name = "최종회차", length = 10)
    private String lastInstallment;

    @Column(name = "최종월도", length = 6)
    private String lastPaymentMonth;

    @Column(name = "최종납입일", length = 10)
    private String lastPaymentDate;

    @Column(name = "계약자명", length = 100)
    private String contractorName;

    @Column(name = "주피보험자", length = 100)
    private String insuredName;

    @Column(name = "계약상태", length = 10)
    private String contractStatus;

    @Column(name = "계약상태_원수사", length = 50)
    private String contractStatusInsurer;

    @Column(name = "계약상세상태", length = 10)
    private String contractDetailStatus;

    @Column(name = "계약구분", length = 20)
    private String contractType;

    @Column(name = "소멸일자", length = 10)
    private String expiryDate;

    @Column(name = "비고", length = 500)
    private String remarks;

    @Column(name = "계약반영여부", length = 2)
    private String contractReflectedYn;

    @Column(name = "계약미반영사유", length = 200)
    private String nonReflectionReason;

    @lombok.Data
    @NoArgsConstructor
    @lombok.AllArgsConstructor
    public static class Id implements java.io.Serializable {
        private String insuranceCompanyCode;
        private String policyNumber;
    }
}
