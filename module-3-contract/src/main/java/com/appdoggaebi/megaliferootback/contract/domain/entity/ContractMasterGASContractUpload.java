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
@Table(name = "계약마스터_GA_신계약업로드")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractMasterGASContractUpload.Id.class)
public class ContractMasterGASContractUpload {

    @jakarta.persistence.Id
    @Column(name = "사업단", length = 10)
    private String businessUnitCode;

    @jakarta.persistence.Id
    @Column(name = "작업일자", length = 8)
    private String workDate;

    @jakarta.persistence.Id
    @Column(name = "제휴사", length = 10)
    private String partnerCompany;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "모집사원코드", length = 15)
    private String recruitEmployeeCode;

    @Column(name = "수금사원코드", length = 15)
    private String collectionEmployeeCode;

    @Column(name = "계약자", length = 50)
    private String contractor;

    @Column(name = "계약자_생년월일", length = 8)
    private String contractor_BirthDate;

    @Column(name = "계약자_휴대폰", length = 15)
    private String contractor_Mobile;

    @Column(name = "피보험자", length = 50)
    private String insured;

    @Column(name = "피보험자_생년월일", length = 8)
    private String insured_BirthDate;

    @Column(name = "피보험자_휴대폰", length = 15)
    private String insured_Mobile;

    @Column(name = "상품명", length = 250)
    private String productName;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "보험시작일자", length = 10)
    private String insuranceStartDate;

    @Column(name = "보험종료일자", length = 10)
    private String insuranceEndDate;

    @Column(name = "납입보험료")
    private Long paidPremium;

    @Column(name = "환산보험료")
    private Long convertedPremium;

    @Column(name = "수금방법", length = 20)
    private String collectionMethod;

    @Column(name = "이체일자", length = 10)
    private String transferDate;

    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @Column(name = "납입기간_년납")
    private Long colUnnamed;

    @Column(name = "납입기간_세납")
    private Long colUnnamed2;

    @Column(name = "계약상태", length = 10)
    private String contractStatus;

    @Column(name = "계약존재여부", length = 1)
    private String contractYn;

    @Column(name = "계약반영여부", length = 1)
    private String contractYn2;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String businessUnitCode;
        private String workDate;
        private String partnerCompany;
        private String policyNumber;
    }
}