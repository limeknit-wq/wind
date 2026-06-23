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
@Table(name = "계약_항목별업로드_백업")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractItemByUploadBO.Id.class)
public class ContractItemByUploadBO {

    @jakarta.persistence.Id
    @Column(name = "업로드번호")
    private Integer uploadNumber;

    @jakarta.persistence.Id
    @Column(name = "작업일자", length = 8)
    private String workDate;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @Column(name = "계약자", length = 200)
    private String contractor;

    @Column(name = "피보험자", length = 200)
    private String insured;

    @Column(name = "보험사상품코드", length = 30)
    private String insuranceProductCode;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "납입보험료")
    private Long paidPremium;

    @Column(name = "환산보험료")
    private Long convertedPremium;

    @Column(name = "이차년환산")
    private Long Conversion;

    @Column(name = "삼차년환산")
    private Long Conversion2;

    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @Column(name = "납입기간", length = 20)
    private String colUnnamed;

    @Column(name = "수금방법", length = 20)
    private String collectionMethod;

    @Column(name = "이체일자", length = 10)
    private String transferDate;

    @Column(name = "소멸일자", length = 10)
    private String expiryDate;

    @Column(name = "생년월일", length = 10)
    private String birthDate;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "최종회차")
    private Integer Installment;

    @Column(name = "최종월도", length = 6)
    private String colUnnamed2;

    @Column(name = "최종납입일", length = 8)
    private String lastPaymentDate;

    @Column(name = "이관여부", length = 10)
    private String Yn;

    @Column(name = "전출일", length = 8)
    private String transferOutDate;

    @Column(name = "전입일", length = 8)
    private String transferInDate;

    @Column(name = "계약반영여부", length = 1)
    private String contractYn;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Integer uploadNumber;
        private String workDate;
        private String insuranceCompanyCode;
        private String policyNumber;
    }
}