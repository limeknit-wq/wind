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
@Table(name = "RAW2_조직사원정보2")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2OrganizationEmployeeInfo2.Id.class)
public class Raw2OrganizationEmployeeInfo2 {

    @jakarta.persistence.Id
    @Column(name = "마감일자", length = 10)
    private String closingDateValue;

    @jakarta.persistence.Id
    @Column(name = "사업부", length = 50)
    private String business;

    @jakarta.persistence.Id
    @Column(name = "본부", length = 50)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "지점", length = 50)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "팀", length = 50)
    private String teamCode;

    @jakarta.persistence.Id
    @Column(name = "성명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "직책", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "사번", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "입사일", length = 50)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "위촉일", length = 50)
    private String commission2;

    @jakarta.persistence.Id
    @Column(name = "해촉일", length = 50)
    private String colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "퇴사일", length = 50)
    private String colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "주민번호", length = 50)
    private String residentNumber;

    @jakarta.persistence.Id
    @Column(name = "생년월일", length = 50)
    private String birthDate;

    @jakarta.persistence.Id
    @Column(name = "음력구분", length = 50)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "생보협회등록일", length = 50)
    private String Registration;

    @jakarta.persistence.Id
    @Column(name = "생보협회", length = 50)
    private String colUnnamed6;

    @jakarta.persistence.Id
    @Column(name = "손보협회등록일", length = 50)
    private String nonLifeAssociationRegistrationDate;

    @jakarta.persistence.Id
    @Column(name = "손보협회", length = 50)
    private String colUnnamed7;

    @jakarta.persistence.Id
    @Column(name = "전화번호", length = 50)
    private String phoneNumber;

    @jakarta.persistence.Id
    @Column(name = "휴대폰", length = 50)
    private String mobile;

    @jakarta.persistence.Id
    @Column(name = "은행명", length = 50)
    private String bankName;

    @jakarta.persistence.Id
    @Column(name = "예금주", length = 50)
    private String accountHolder;

    @jakarta.persistence.Id
    @Column(name = "계좌번호", length = 50)
    private String accountNumber;

    @jakarta.persistence.Id
    @Column(name = "우편번호", length = 50)
    private String zipCode;

    @jakarta.persistence.Id
    @Column(name = "주소", length = 100)
    private String colUnnamed8;

    @jakarta.persistence.Id
    @Column(name = "상세주소", length = 100)
    private String detail;

    @jakarta.persistence.Id
    @Column(name = "참고1", length = 100)
    private String col1;

    @jakarta.persistence.Id
    @Column(name = "참고2", length = 100)
    private String col2;

    @jakarta.persistence.Id
    @Column(name = "참고3", length = 100)
    private String col3;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closingDateValue;
        private String business;
        private String headquartersCode;
        private String subBranchCode;
        private String teamCode;
        private String Name;
        private String colUnnamed;
        private String colUnnamed2;
        private String colUnnamed3;
        private String commission2;
        private String colUnnamed4;
        private String colUnnamed5;
        private String residentNumber;
        private String birthDate;
        private String Category;
        private String Registration;
        private String colUnnamed6;
        private String nonLifeAssociationRegistrationDate;
        private String colUnnamed7;
        private String phoneNumber;
        private String mobile;
        private String bankName;
        private String accountHolder;
        private String accountNumber;
        private String zipCode;
        private String colUnnamed8;
        private String detail;
        private String col1;
        private String col2;
        private String col3;
    }
}