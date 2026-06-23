package com.appdoggaebi.megaliferootback.commission.domain.entity;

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
@Table(name = "Pay_수입수수료_증권번호별")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PaySOCommissionPolicyNumber2By.Id.class)
public class PaySOCommissionPolicyNumber2By {

    @jakarta.persistence.Id
    @Column(name = "지급년월", length = 8)
    private String payment;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "증번ID")
    private Long policyNumberID;

    @Column(name = "사용인코드", length = 50)
    private String agentCode;

    @Column(name = "상품코드", length = 100)
    private String productCode;

    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @Column(name = "보험료", columnDefinition = "float")
    private Double premium;

    @Column(name = "환산보험료", columnDefinition = "float")
    private Double convertedPremium;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "상품구분", length = 50)
    private String productType;

    @Column(name = "계약일자", length = 20)
    private String contractDate;

    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @Column(name = "납입방법", length = 50)
    private String paymentMethod;

    @Column(name = "납입상태", length = 50)
    private String Status;

    @Column(name = "시스템납입상태", length = 50)
    private String Status2;

    @Column(name = "지급액", columnDefinition = "float")
    private Double paymentAmount;

    @Column(name = "성적", columnDefinition = "float")
    private Double colUnnamed;

    @Column(name = "환수율", columnDefinition = "float")
    private Double refundRate;

    @Column(name = "BC", columnDefinition = "float")
    private Double bc;

    @Column(name = "손보구분코드", columnDefinition = "char(1)")
    private String CategoryCode;

    @Column(name = "Factor1", columnDefinition = "float")
    private Double factor1;

    @Column(name = "Factor2", columnDefinition = "float")
    private Double factor2;

    @Column(name = "Factor3", columnDefinition = "float")
    private Double factor3;

    @Column(name = "Factor4", columnDefinition = "float")
    private Double factor4;

    @Column(name = "Factor5", columnDefinition = "float")
    private Double factor5;

    @Column(name = "Factor6", columnDefinition = "float")
    private Double factor6;

    @Column(name = "Factor7", columnDefinition = "float")
    private Double factor7;

    @Column(name = "Factor8", columnDefinition = "float")
    private Double factor8;

    @Column(name = "Factor9", columnDefinition = "float")
    private Double factor9;

    @Column(name = "Factor10", columnDefinition = "float")
    private Double factor10;

    @Column(name = "Factor11", columnDefinition = "float")
    private Double factor11;

    @Column(name = "Factor12", columnDefinition = "float")
    private Double factor12;

    @Column(name = "Factor13", columnDefinition = "float")
    private Double factor13;

    @Column(name = "Factor14", columnDefinition = "float")
    private Double factor14;

    @Column(name = "Factor15", columnDefinition = "float")
    private Double factor15;

    @Column(name = "Factor16", columnDefinition = "float")
    private Double factor16;

    @Column(name = "Factor17", columnDefinition = "float")
    private Double factor17;

    @Column(name = "Factor18", columnDefinition = "float")
    private Double factor18;

    @Column(name = "Factor19", columnDefinition = "float")
    private Double factor19;

    @Column(name = "Factor20", columnDefinition = "float")
    private Double factor20;

    @Column(name = "Factor21", columnDefinition = "float")
    private Double factor21;

    @Column(name = "Factor22", columnDefinition = "float")
    private Double factor22;

    @Column(name = "Factor23", columnDefinition = "float")
    private Double factor23;

    @Column(name = "Factor24", columnDefinition = "float")
    private Double factor24;

    @Column(name = "Factor25", columnDefinition = "float")
    private Double factor25;

    @Column(name = "Factor26", columnDefinition = "float")
    private Double factor26;

    @Column(name = "Factor27", columnDefinition = "float")
    private Double factor27;

    @Column(name = "Factor28", columnDefinition = "float")
    private Double factor28;

    @Column(name = "Factor29", columnDefinition = "float")
    private Double factor29;

    @Column(name = "Factor30", columnDefinition = "float")
    private Double factor30;

    @Column(name = "구분", length = 50)
    private String category;

    @Column(name = "엑셀파일명", length = 50)
    private String FileName;

    @Column(name = "성적2차", columnDefinition = "float")
    private Double col2;

    @Column(name = "보험사지급액", columnDefinition = "float")
    private Double insuranceCompanyPaymentAmount;

    @Column(name = "납기", columnDefinition = "float")
    private Double colUnnamed2;

    @Column(name = "상품그룹", length = 50)
    private String product;

    @Column(name = "보험사성적", columnDefinition = "float")
    private Double insuranceCompany;

    @Column(name = "비고", length = 100)
    private String remarks;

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
        private String payment;
        private String insuranceCompanyCode;
        private String policyNumber;
    }
}