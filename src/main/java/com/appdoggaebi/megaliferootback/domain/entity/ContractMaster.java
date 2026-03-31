package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "계약마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class ContractMaster {

    @Id
    @Column(name = "계약코드")
    private Integer contractCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "모집사원코드")
    private Employee recruitEmployee;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "수금사원코드")
    private Employee collectionEmployee;

    @Column(name = "계약구분", length = 20)
    private String contractType;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "제휴사")
    private InsuranceCompanyCode partnerCompany;

    @Column(name = "상품종류", length = 20)
    private String productCategory;

    @Column(name = "상품코드", length = 30)
    private String productCode;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "구분", length = 30)
    private String category;

    @Column(name = "계약상태", length = 10)
    private String contractStatus;

    @Column(name = "납입보험료")
    private Integer paidInsurancePremium;

    @Column(name = "환산보험료")
    private Integer convertedInsurancePremium;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "개시일자", length = 10)
    private String startDate;

    @Column(name = "만기일자", length = 10)
    private String expiryDate;

    @Column(name = "보험만기", length = 10)
    private String insuranceExpiry;

    @Column(name = "보험만기구분", length = 20)
    private String insuranceExpiryType;

    @Column(name = "초회납일", length = 10)
    private String firstPaymentDate;

    @Column(name = "이체일자", length = 10)
    private String transferDate;

    @Column(name = "수금방법", length = 20)
    private String collectionMethod;

    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @Column(name = "납입기간", length = 10)
    private String paymentPeriod;

    @Column(name = "납입구분", length = 10)
    private String paymentType;

    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @Column(name = "계약자", length = 30)
    private String contractor;

    @Column(name = "계약자구분", length = 30)
    private String contractorType;

    @Column(name = "계약자주민번호", length = 13)
    private String contractorResidentNumber;

    @Column(name = "계약자휴대폰", length = 15)
    private String contractorMobile;

    @Column(name = "계약자전화번호", length = 15)
    private String contractorPhone;

    @Column(name = "계약자우편번호", length = 6)
    private String contractorZipCode;

    @Column(name = "계약자집주소", length = 150)
    private String contractorHomeAddress;

    @Column(name = "계약자직장우편번호", length = 6)
    private String contractorWorkZipCode;

    @Column(name = "계약자직장주소", length = 150)
    private String contractorWorkAddress;

    @Column(name = "계약자직장전화", length = 15)
    private String contractorWorkPhone;

    @Column(name = "계약자이메일", length = 50)
    private String contractorEmail;

    @Column(name = "계약자우편물수령", length = 15)
    private String contractorMailReceive;

    @Column(name = "피보험자", length = 30)
    private String insured;

    @Column(name = "피보험자구분", length = 30)
    private String insuredType;

    @Column(name = "피보험자주민번호", length = 13)
    private String insuredResidentNumber;

    @Column(name = "피보험자휴대폰", length = 15)
    private String insuredMobile;

    @Column(name = "피보험자전화번호", length = 15)
    private String insuredPhone;

    @Column(name = "피보험자우편번호", length = 6)
    private String insuredZipCode;

    @Column(name = "피보험자집주소", length = 150)
    private String insuredHomeAddress;

    @Column(name = "피보험자직장우편번호", length = 6)
    private String insuredWorkZipCode;

    @Column(name = "피보험자직장주소", length = 150)
    private String insuredWorkAddress;

    @Column(name = "피보험자직장전화", length = 15)
    private String insuredWorkPhone;

    @Column(name = "피보험자이메일", length = 50)
    private String insuredEmail;

    @Column(name = "피보험자우편물수령", length = 15)
    private String insuredMailReceive;

    @Column(name = "사업자등록번호", length = 20)
    private String businessRegistrationNumber;

    @Column(name = "차량번호", length = 20)
    private String vehicleNumber;

    @Column(name = "지역", length = 20)
    private String region;

    @Column(name = "보류회차")
    private Integer holdInstallment;

    @Column(name = "상태변경일자", length = 10)
    private String statusChangeDate;

    @Column(name = "계약등록구분", length = 10)
    private String contractRegistrationType;

    @Column(name = "수납적용일자", length = 10)
    private String collectionApplyDate;

    @Column(name = "최종납입월도", length = 8)
    private String lastPaymentMonth;

    @Column(name = "최종납입일자", length = 10)
    private String lastPaymentDate;

    @Column(name = "본인가족여부", length = 20)
    private String selfFamilyYn;

    @Column(name = "부활일자", length = 10)
    private String revivalDate;

    @Column(name = "실납입금액")
    private Long actualPaidAmount;

    @Column(name = "계약상세상태", length = 20)
    private String contractDetailStatus;

    @Column(name = "이관계약", length = 50)
    private String transferContract;

    @Column(name = "세제적격", length = 1)
    private String taxQualification;

    @Column(name = "종피보험자", length = 50)
    private String subInsured;

    @Column(name = "종피보험자구분", length = 50)
    private String subInsuredType;

    @Column(name = "종피보험자생년월일", length = 10)
    private String subInsuredBirthDate;

    @Column(name = "종피보험자휴대전화", length = 20)
    private String subInsuredMobile;

    @Column(name = "종피보험자우편번호", length = 6)
    private String subInsuredZipCode;

    @Column(name = "종피보험자집주소", length = 150)
    private String subInsuredHomeAddress;

    @Column(name = "종피보험자상세주소", length = 100)
    private String subInsuredDetailAddress;

    @Column(name = "본사관리비고", length = 1000)
    private String headOfficeManagementRemarks;

    @Column(name = "보험가입급액")
    private Long insuranceAmount;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "등록자")
    private Employee registrar;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "수정자")
    private Employee modifier;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;
}
