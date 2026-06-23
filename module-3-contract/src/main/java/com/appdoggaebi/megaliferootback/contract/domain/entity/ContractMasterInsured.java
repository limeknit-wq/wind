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
@Table(name = "계약마스터_피보험자")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractMasterInsured.Id.class)
public class ContractMasterInsured {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "고객구분", length = 50)
    private String customerType;

    @Column(name = "피보험자구분", length = 1)
    private String insuredCategory;

    @Column(name = "피보험자명", length = 80)
    private String insuredName;

    @Column(name = "피보험자주민번호", length = 15)
    private String insuredResidentNumber;

    @Column(name = "외국인구분", length = 1)
    private String Category;

    @Column(name = "피보험자전화번호", length = 20)
    private String insuredPhoneNumber;

    @Column(name = "피보험자전화번호2", length = 20)
    private String insuredPhoneNumber2;

    @Column(name = "피보험자전화번호3", length = 20)
    private String insuredPhoneNumber3;

    @Column(name = "피보험자휴대폰번호", length = 20)
    private String insuredMobileNumber;

    @Column(name = "피보험자휴대폰번호2", length = 20)
    private String insuredMobileNumber2;

    @Column(name = "피보험자휴대폰번호3", length = 20)
    private String insuredMobileNumber3;

    @Column(name = "피보험자이메일", length = 50)
    private String insuredEmail;

    @Column(name = "피보험자우편번호", length = 6)
    private String insuredZipCode;

    @Column(name = "피보험자주소", length = 100)
    private String insured;

    @Column(name = "피보험자상세주소", length = 100)
    private String insuredDetail;

    @Column(name = "CEO명", length = 200)
    private String cEOName;

    @Column(name = "메모", length = 500)
    private String memo;

    @Column(name = "피보험자생년월일", length = 8)
    private String insuredBirthDate;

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
        private String insuranceCompanyCode;
        private String policyNumber;
        private Long serialNumber;
    }
}