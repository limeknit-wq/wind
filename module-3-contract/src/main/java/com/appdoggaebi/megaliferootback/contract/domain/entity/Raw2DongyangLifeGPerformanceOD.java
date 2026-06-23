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

@Entity
@Table(name = "RAW2_동양생명_고성과우대")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2DongyangLifeGPerformanceOD.Id.class)
public class Raw2DongyangLifeGPerformanceOD {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "지점", length = 50)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "지점명", length = 50)
    private String subBranchName;

    @jakarta.persistence.Id
    @Column(name = "사번", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "사원명", length = 50)
    private String employeeName;

    @jakarta.persistence.Id
    @Column(name = "모집사업단", length = 50)
    private String recruitBusinessUnitCode;

    @jakarta.persistence.Id
    @Column(name = "모집지점", length = 50)
    private String recruitSubBranchCode;

    @jakarta.persistence.Id
    @Column(name = "모집사번", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "모집사원명", length = 50)
    private String recruitEmployeeName;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 200)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "장단구분", length = 50)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "상품구분", length = 50)
    private String productType;

    @jakarta.persistence.Id
    @Column(name = "납방", length = 50)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "실수방", length = 50)
    private String colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "가입금액")
    private Long Amount;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "월납기준보험료")
    private Long StandardPremium;

    @jakarta.persistence.Id
    @Column(name = "초년도환산p")
    private Long YearConversionp;

    @jakarta.persistence.Id
    @Column(name = "차년도환산p")
    private Long YearConversionp2;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 50)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "최종월도", length = 50)
    private String colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "최종회차", length = 50)
    private String Installment;

    @jakarta.persistence.Id
    @Column(name = "고성과법인우대보너스")
    private Long Performance;

    @jakarta.persistence.Id
    @Column(name = "규정", length = 200)
    private String rule;

    @jakarta.persistence.Id
    @Column(name = "사업단", length = 50)
    private String businessUnitCode;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String subBranchCode;
        private String subBranchName;
        private String colUnnamed;
        private String employeeName;
        private String recruitBusinessUnitCode;
        private String recruitSubBranchCode;
        private String colUnnamed2;
        private String recruitEmployeeName;
        private String productCode;
        private String productName;
        private String Category;
        private String productType;
        private String colUnnamed3;
        private String colUnnamed4;
        private Long Amount;
        private Long totalPremium;
        private Long StandardPremium;
        private Long YearConversionp;
        private Long YearConversionp2;
        private String contractDate;
        private String colUnnamed5;
        private String Installment;
        private Long Performance;
        private String rule;
        private String businessUnitCode;
    }
}