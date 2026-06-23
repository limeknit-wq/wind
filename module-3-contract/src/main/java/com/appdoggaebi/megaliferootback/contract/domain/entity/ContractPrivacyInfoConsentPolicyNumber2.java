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
@Table(name = "계약_개인정보동의_증권번호")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractPrivacyInfoConsentPolicyNumber2.Id.class)
public class ContractPrivacyInfoConsentPolicyNumber2 {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "고객ID")
    private Long customerId;

    @jakarta.persistence.Id
    @Column(name = "보험사", length = 10)
    private String insuranceCompany;

    @jakarta.persistence.Id
    @Column(name = "계약자구분", length = 3)
    private String contractorType;

    @Column(name = "고객구분", length = 3)
    private String customerType;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "동의서작성일", length = 8)
    private String consentDate;

    @Column(name = "보험계약관리동의", length = 1)
    private String insuranceContractManagementConsent;

    @Column(name = "금융상품소개동의", length = 1)
    private String financialProductIntroConsent;

    @Column(name = "전화", length = 1)
    private String telephone;

    @Column(name = "문자", length = 1)
    private String sms;

    @Column(name = "이메일", length = 1)
    private String email;

    @Column(name = "우편", length = 1)
    private String mail;

    @Column(name = "보유기간")
    private Integer retentionPeriod;

    @Column(name = "파일명", length = 100)
    private String fileName;

    @Column(name = "파일경로", length = 200)
    private String filePath;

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
        private Long serialNumber;
        private Long customerId;
        private String insuranceCompany;
        private String contractorType;
    }
}