package com.appdoggaebi.megaliferootback.contract.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.time.LocalDateTime;

@Entity
@Table(name = "계약마스터_GA")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class ContractMasterGa {

    @Id
    @Column(name = "계약코드")
    private Integer contractCode;

    @Column(name = "모집사원코드", length = 15)
    private String recruitEmployeeCode;

    @Column(name = "수금사원코드", length = 15)
    private String collectionEmployeeCode;

    @Column(name = "계약구분", length = 20)
    private String contractType;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "제휴사", length = 50)
    private String partnerCompany;

    @Column(name = "보종코드", length = 10)
    private String insuranceTypeCode;

    @Column(name = "보종상세", length = 10)
    private String insuranceTypeDetail;

    @Column(name = "상품종류", length = 20)
    private String productCategory;

    @Column(name = "보험사상품코드", length = 30)
    private String insuranceProductCode;

    @Column(name = "상품코드", length = 30)
    private String productCode;

    @Column(name = "상품명", length = 250)
    private String productName;

    @Column(name = "구분", length = 30)
    private String category;

    @Column(name = "계약상태", length = 10)
    private String contractStatus;

    @Column(name = "납입보험료")
    private Integer paidPremium;

    @Column(name = "환산보험료")
    private Integer convertedPremium;

    @Column(name = "환산보험료2차")
    private Integer convertedPremium2;

    @Column(name = "환산보험료3차")
    private Integer convertedPremium3;

    @Column(name = "효율성적")
    private Integer Rate;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "개시일자", length = 10)
    private String DateValue;

    @Column(name = "만기일자", length = 10)
    private String maturityDate;

    @Column(name = "보험만기", length = 10)
    private String insurance;

    @Column(name = "보험만기구분", length = 20)
    private String insuranceCategory;

    @Column(name = "초회납일", length = 10)
    private String colUnnamed;

    @Column(name = "이체일자", length = 10)
    private String transferDate;

    @Column(name = "수금방법", length = 20)
    private String collectionMethod;

    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @Column(name = "납입기간", length = 10)
    private String colUnnamed2;

    @Column(name = "납입구분", length = 10)
    private String paymentCategory;

    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @Column(name = "계약자", length = 50)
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
    private String contractor2;

    @Column(name = "계약자집상세주소", length = 100)
    private String contractorDetail;

    @Column(name = "계약자직장우편번호", length = 6)
    private String contractorZipCode2;

    @Column(name = "계약자직장주소", length = 150)
    private String contractor3;

    @Column(name = "계약자직장전화", length = 15)
    private String contractorTelephone;

    @Column(name = "계약자이메일", length = 50)
    private String contractorEmail;

    @Column(name = "계약자우편물수령", length = 15)
    private String contractorMail;

    @Column(name = "피보험자", length = 50)
    private String insured;

    @Column(name = "피보험자구분", length = 30)
    private String insuredCategory;

    @Column(name = "피보험자주민번호", length = 13)
    private String insuredResidentNumber;

    @Column(name = "피보험자휴대폰", length = 15)
    private String insuredMobile;

    @Column(name = "피보험자전화번호", length = 15)
    private String insuredPhoneNumber;

    @Column(name = "피보험자우편번호", length = 6)
    private String insuredZipCode;

    @Column(name = "피보험자집주소", length = 150)
    private String insured2;

    @Column(name = "피보험자집상세주소", length = 100)
    private String insuredDetail;

    @Column(name = "피보험자직장우편번호", length = 6)
    private String insuredZipCode2;

    @Column(name = "피보험자직장주소", length = 150)
    private String insured3;

    @Column(name = "피보험자직장전화", length = 15)
    private String insuredTelephone;

    @Column(name = "피보험자이메일", length = 50)
    private String insuredEmail;

    @Column(name = "피보험자우편물수령", length = 15)
    private String insuredMail;

    @Column(name = "사업자등록번호", length = 20)
    private String businessRegistrationNumber;

    @Column(name = "차량번호", length = 20)
    private String vehicleNumber;

    @Column(name = "지역", length = 20)
    private String colUnnamed3;

    @Column(name = "보류회차")
    private Integer Installment;

    @Column(name = "상태변경일자", length = 10)
    private String statusChangeDate;

    @Column(name = "계약등록구분", length = 10)
    private String contractRegistrationCategory;

    @Column(name = "수납적용일자", length = 10)
    private String collectionApplyDate;

    @Column(name = "최종납입월도", length = 8)
    private String lastPaymentMonth;

    @Column(name = "최종납입일자", length = 10)
    private String lastPayDate;

    @Column(name = "본인가족여부", length = 20)
    private String FamilyYn;

    @Column(name = "부활일자", length = 10)
    private String DateValue2;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "수정자", length = 20)
    private String modifier;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Column(name = "실납입금액")
    private Long Amount;

    @Column(name = "계약상세상태", length = 50)
    private String contractDetailStatus;

    @Column(name = "이관계약", length = 50)
    private String Contract;

    @Column(name = "세제적격", length = 1)
    private String colUnnamed4;

    @Column(name = "종피보험자", length = 50)
    private String insuredAlt;

    @Column(name = "종피보험자구분", length = 50)
    private String insuredCategoryAlt;

    @Column(name = "종피보험자생년월일", length = 10)
    private String InsuredBirthDate;

    @Column(name = "종피보험자휴대전화", length = 20)
    private String insuredTelephoneAlt;

    @Column(name = "종피보험자우편번호", length = 6)
    private String insuredZipCodeAlt;

    @Column(name = "종피보험자집주소", length = 150)
    private String insured2Alt;

    @Column(name = "종피보험자집상세주소", length = 100)
    private String insuredDetailAlt;

    @Column(name = "구증권번호", length = 50)
    private String policyNumberAlt;

    @Column(name = "DB계약적용여부", length = 1)
    private String dBContractYn;

    @Column(name = "간편등록일자", length = 8)
    private String RegisterDate;

}