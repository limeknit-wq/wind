package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_마감_사원마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyClosingEmployeeMaster.Id.class)
public class SyClosingEmployeeMaster {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "사원명", length = 40)
    private String employeeName;

    @Column(name = "주민번호", length = 30)
    private String residentNumber;

    @Column(name = "성별", length = 10)
    private String gender;

    @Column(name = "직책", length = 100)
    private String colUnnamed;

    @Column(name = "사원구분", length = 8)
    private String employeeType;

    @Column(name = "입사일자", length = 8)
    private String joinDate;

    @Column(name = "퇴직일자", length = 8)
    private String resignDate;

    @Column(name = "사업단", length = 10)
    private String businessUnitCode;

    @Column(name = "본부", length = 10)
    private String headquartersCode;

    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @Column(name = "센터", length = 10)
    private String colUnnamed2;

    @Column(name = "팀", length = 10)
    private String teamCode;

    @Column(name = "직상점포코드", length = 10)
    private String directStoreCode;

    @Column(name = "사업단명", length = 80)
    private String businessUnitName;

    @Column(name = "본부명", length = 80)
    private String headquartersName;

    @Column(name = "지점명", length = 80)
    private String subBranchName;

    @Column(name = "센터명", length = 80)
    private String Name;

    @Column(name = "팀명", length = 80)
    private String teamName;

    @Column(name = "직급코드", length = 10)
    private String positionGradeCode;

    @Column(name = "직급명", length = 100)
    private String positionGradeName;

    @Column(name = "권한코드", length = 10)
    private String authorityCode;

    @Column(name = "권한명", length = 50)
    private String Name2;

    @Column(name = "조직권한코드", length = 10)
    private String organizationAuthorityCode;

    @Column(name = "조직권한명", length = 40)
    private String organizationName;

    @Column(name = "재직여부", length = 4)
    private String Yn;

    @Column(name = "재직구분명", length = 100)
    private String employmentTypeName;

    @Column(name = "퇴직여부", length = 1)
    private String resignedYn;

    @Column(name = "휴대폰", length = 90)
    private String mobile;

    @Column(name = "전화번호", length = 20)
    private String phoneNumber;

    @Column(name = "주민등록지우편번호", length = 10)
    private String registeredZipCode;

    @Column(name = "주민등록지주소1", length = 200)
    private String registeredAddress1;

    @Column(name = "주민등록지주소2", length = 200)
    private String registeredAddress2;

    @Column(name = "협회고유번호", length = 20)
    private String associationUniqueNumber;

    @Column(name = "수수료등급")
    private Integer commissionGrade;

    @Column(name = "자동차등급")
    private Integer autoGrade;

    @Column(name = "일반등급")
    private Integer generalGrade;

    @Column(name = "적립등급")
    private Integer accumulationGrade;

    @Column(name = "유지등급")
    private Integer maintenanceGrade;

    @Column(name = "손보등급")
    private Integer nonLifeGrade;

    @Column(name = "손보유지등급")
    private Integer nonLifeMaintenanceGrade;

    @Column(name = "소속지점협회코드", length = 50)
    private String affiliatedBranchAssociationCode;

    @Column(name = "생보사", length = 10)
    private String lifeInsuranceCompany;

    @Column(name = "생보사자격", length = 10)
    private String lifeInsuranceQualification;

    @Column(name = "손보사", length = 10)
    private String nonLifeInsuranceCompany;

    @Column(name = "손보사자격", length = 10)
    private String nonLifeInsuranceQualification;

    @Column(name = "제3보자격", length = 10)
    private String thirdInsuranceQualification;

    @Column(name = "변액자격", length = 10)
    private String variableQualification;

    @Column(name = "변액번호", length = 30)
    private String variableNumber;

    @Column(name = "변액일자", length = 8)
    private String variableDate;

    @Column(name = "변액자격증종류", length = 10)
    private String variableCertificateType;

    @Column(name = "계좌번호", length = 30)
    private String accountNumber;

    @Column(name = "은행", length = 10)
    private String bank;

    @Column(name = "예금주", length = 50)
    private String accountHolder;

    @Column(name = "계좌비고", length = 500)
    private String accountRemarks;

    @Column(name = "협회등록상태", length = 1)
    private String associationRegistrationStatus;

    @Column(name = "개명여부", length = 1)
    private String NameYn;

    @Column(name = "개명전_사원명", length = 30)
    private String Name_EmployeeName;

    @Column(name = "소득구분_근로소득", length = 1)
    private String Category;

    @Column(name = "소득구분_사업소득", length = 1)
    private String Category_Business;

    @Column(name = "소득구분_기타소득", length = 1)
    private String Category_Etc;

    @Column(name = "소득구분_입력항목", length = 50)
    private String Category_Item;

    @Column(name = "생보협회경력여부", length = 2)
    private String CareerYn;

    @Column(name = "손보협회경력여부", length = 2)
    private String CareerYn2;

    @Column(name = "생보협회등록일자", length = 8)
    private String registerDateAlt;

    @Column(name = "손보협회등록일자", length = 8)
    private String nonLifeAssociationRegistrationDate;

    @Column(name = "생보협회말소일자", length = 8)
    private String DateValue;

    @Column(name = "손보협회말소일자", length = 8)
    private String DateValue2;

    @Column(name = "생보자격구분", length = 10)
    private String QualificationType;

    @Column(name = "손보자격구분", length = 10)
    private String QualificationType2;

    @Column(name = "생보협회보험사", length = 10)
    private String InsuranceCompany;

    @Column(name = "손보협회보험사", length = 10)
    private String InsuranceCompany2;

    @Column(name = "생보교육이수여부", length = 1)
    private String TrainingCompletedYn;

    @Column(name = "생보교육시작일자", length = 8)
    private String EducationStartDate;

    @Column(name = "생보교육종료일자", length = 8)
    private String EducationEndDate;

    @Column(name = "손보교육이수여부", length = 1)
    private String TrainingCompletedYn2;

    @Column(name = "손보교육시작일자", length = 8)
    private String EducationStartDate2;

    @Column(name = "손보교육종료일자", length = 8)
    private String EducationEndDate2;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String employeeCode;
    }
}