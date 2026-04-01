package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_후보자_임직원")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeHBJOJO.Id.class)
public class EmployeeHBJOJO {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @Column(name = "신청자_사원코드", length = 10)
    private String application_EmployeeCode;

    @Column(name = "입사일자", length = 8)
    private String joinDate;

    @Column(name = "진행상태", length = 10)
    private String progressStatus;

    @Column(name = "사업단_승인완료일", length = 8)
    private String businessUnitCode;

    @Column(name = "사업단_승인자", length = 10)
    private String businessUnitCode_Approver;

    @Column(name = "사업단_미승인사유", length = 80)
    private String businessUnitCode2;

    @Column(name = "본사_승인완료일", length = 8)
    private String colUnnamed;

    @Column(name = "본사_승인자", length = 10)
    private String Approver;

    @Column(name = "본사_미승인사유", length = 80)
    private String colUnnamed2;

    @Column(name = "직상점포코드", length = 10)
    private String directStoreCode;

    @Column(name = "성명", length = 50)
    private String Name;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "주민번호앞", length = 6)
    private String residentNumber;

    @Column(name = "주민번호뒤", length = 7)
    private String residentNumber2;

    @Column(name = "증명사진_파일명", length = 100)
    private String NamePhoto_FileName;

    @Column(name = "증명사진_파일경로", length = 200)
    private String NamePhoto_FilePath;

    @Column(name = "영문명", length = 50)
    private String Name2;

    @Column(name = "직급코드", length = 10)
    private String positionGradeCode;

    @Column(name = "직책코드", length = 10)
    private String positionCode;

    @Column(name = "권한코드", length = 10)
    private String authorityCode;

    @Column(name = "우편번호", length = 6)
    private String zipCode;

    @Column(name = "주소", length = 200)
    private String colUnnamed3;

    @Column(name = "주소상세", length = 200)
    private String Detail;

    @Column(name = "휴대폰1", length = 3)
    private String mobile1;

    @Column(name = "휴대폰2", length = 4)
    private String mobile2;

    @Column(name = "휴대폰3", length = 4)
    private String mobile3;

    @Column(name = "이메일", length = 100)
    private String email;

    @Column(name = "소득구분", length = 10)
    private String Category;

    @Column(name = "유치사원", length = 10)
    private String Employee;

    @Column(name = "실제생일", length = 8)
    private String actualBirthday;

    @Column(name = "생일음양", length = 1)
    private String colUnnamed4;

    @Column(name = "내외국인", length = 1)
    private String colUnnamed5;

    @Column(name = "국적", length = 80)
    private String nationality;

    @Column(name = "체류정보", length = 100)
    private String Info;

    @Column(name = "개명여부", length = 1)
    private String NameYn;

    @Column(name = "개명전이름", length = 50)
    private String Name3;

    @Column(name = "장애인구분", length = 10)
    private String Category2;

    @Column(name = "계좌_관계", length = 10)
    private String account;

    @Column(name = "계좌_은행코드", length = 10)
    private String account_BankCode;

    @Column(name = "계좌_예금주", length = 80)
    private String account_AccountHolder;

    @Column(name = "계좌_계좌번호", length = 80)
    private String account_AccountNumber;

    @Column(name = "계좌_비고", length = 100)
    private String account_Remarks;

    @Column(name = "내근여부", length = 1)
    private String Yn;

    @Column(name = "직통번호1", length = 3)
    private String Number1;

    @Column(name = "직통번호2", length = 4)
    private String Number2;

    @Column(name = "직통번호3", length = 4)
    private String Number3;

    @Column(name = "협회_고유번호", length = 20)
    private String UniqueNumber;

    @Column(name = "생보협회_신청여부", length = 1)
    private String ApplicationYn;

    @Column(name = "생보협회_자격", length = 3)
    private String Qualification;

    @Column(name = "생보협회_경력여부", length = 2)
    private String CareerYn;

    @Column(name = "생보협회_등록일자", length = 8)
    private String registerDateAlt;

    @Column(name = "생보협회_보험사", length = 10)
    private String InsuranceCompany;

    @Column(name = "손보협회_신청여부", length = 1)
    private String ApplicationYn2;

    @Column(name = "손보협회_경력여부", length = 2)
    private String CareerYn2;

    @Column(name = "손보협회_자격", length = 3)
    private String Qualification2;

    @Column(name = "손보협회_등록일자", length = 8)
    private String RegisterDate2;

    @Column(name = "손보협회_보험사", length = 10)
    private String InsuranceCompany2;

    @Column(name = "재입사여부", length = 2)
    private String Yn2;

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
        private String requestDate;
    }
}