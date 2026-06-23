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
@Table(name = "계약_고객마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class ContractCustomerMaster {

    @Id
    @Column(name = "고객번호")
    private Long customerNumber;

    @Column(name = "관리사원코드", length = 10)
    private String managerEmployeeCode;

    @Column(name = "고객생년월일", length = 8)
    private String customerBirthDate;

    @Column(name = "고객주민번호", length = 15)
    private String customerResidentNumber;

    @Column(name = "고객명", length = 25)
    private String customerName;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "증권번호", length = 30)
    private String policyNumber;

    @Column(name = "전화", length = 15)
    private String telephone;

    @Column(name = "휴대폰", length = 15)
    private String mobile;

    @Column(name = "주민등록지주소1", length = 200)
    private String registeredAddress1;

    @Column(name = "주민등록지주소2", length = 100)
    private String registeredAddress2;

    @Column(name = "주민등록지우편번호", length = 6)
    private String registeredZipCode;

    @Column(name = "직장명", length = 50)
    private String Name;

    @Column(name = "직함업종", length = 50)
    private String colUnnamed;

    @Column(name = "직장전화", length = 15)
    private String telephoneAlt;

    @Column(name = "직장팩스", length = 15)
    private String colUnnamed2;

    @Column(name = "직장주소1", length = 200)
    private String Address1;

    @Column(name = "직장주소2", length = 100)
    private String Address2;

    @Column(name = "직장주소우편번호", length = 6)
    private String ZipCode;

    @Column(name = "이메일", length = 50)
    private String email;

    @Column(name = "사진", length = 100)
    private String photo;

    @Column(name = "피보험자1", length = 30)
    private String insured1;

    @Column(name = "피보험자2", length = 30)
    private String insured2;

    @Column(name = "피보험자3", length = 30)
    private String insured3;

    @Column(name = "소개자", length = 30)
    private String colUnnamed3;

    @Column(name = "소개자연락처", length = 15)
    private String colUnnamed4;

    @Column(name = "자동이체은행", length = 20)
    private String Transfer2Bank;

    @Column(name = "계좌번호", length = 30)
    private String accountNumber;

    @Column(name = "예금주", length = 15)
    private String accountHolder;

    @Column(name = "비고", length = 4000)
    private String remarks;

    @Column(name = "고객그룹")
    private Integer customer;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}