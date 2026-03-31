package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class Employee {

    @Id
    @Column(name = "사원코드", length = 9)
    private String employeeCode;

    @Column(name = "사원명", length = 50)
    private String employeeName;

    @Column(name = "영문명", length = 50)
    private String englishName;

    @Column(name = "주민번호", length = 13)
    private String residentNumber;

    @Column(name = "생일", length = 4)
    private String birthday;

    @Column(name = "생일구분", length = 2)
    private String birthdayType;

    @Column(name = "핸드폰", length = 16)
    private String mobile;

    @Column(name = "집전화", length = 16)
    private String homePhone;

    @Column(name = "이메일", length = 50)
    private String email;

    @Column(name = "자택우편번호", length = 7)
    private String homeZipCode;

    @Column(name = "자택우편주소", length = 250)
    private String homeZipAddress;

    @Column(name = "자택상세주소", length = 250)
    private String homeDetailAddress;

    @Column(name = "직장우편번호", length = 7)
    private String workZipCode;

    @Column(name = "직장우편주소", length = 250)
    private String workZipAddress;

    @Column(name = "직장상세주소", length = 250)
    private String workDetailAddress;

    @Column(name = "직장명", length = 50)
    private String workplaceName;

    @Column(name = "직장전화", length = 16)
    private String workPhone;

    @Column(name = "직장팩스", length = 16)
    private String workFax;

    @Column(name = "유치자코드", length = 9)
    private String recruiterCode;

    @Column(name = "은행코드", length = 3)
    private String bankCode;

    @Column(name = "계좌번호", length = 50)
    private String accountNumber;

    @Column(name = "입사일자", length = 10)
    private String joinDate;

    @Column(name = "위촉일자", length = 10)
    private String commissionDate;

    @Column(name = "해촉일자", length = 10)
    private String dismissalDate;

    @Column(name = "퇴사일자", length = 10)
    private String resignDate;

    @Column(name = "생보사", length = 50)
    private String lifeInsuranceCompany;

    @Column(name = "생보사자격", length = 30)
    private String lifeInsuranceQualification;

    @Column(name = "손보사", length = 50)
    private String nonLifeInsuranceCompany;

    @Column(name = "손보사자격", length = 30)
    private String nonLifeInsuranceQualification;

    @Column(name = "생보사등록일", length = 10)
    private String lifeInsuranceRegistrationDate;

    @Column(name = "생보사말소일", length = 10)
    private String lifeInsuranceCancellationDate;

    @Column(name = "손보사등록일", length = 10)
    private String nonLifeInsuranceRegistrationDate;

    @Column(name = "손보사말소일", length = 10)
    private String nonLifeInsuranceCancellationDate;

    @Column(name = "사원구분", length = 10)
    private String employeeType;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "직책코드")
    private PositionCode positionCode;

    @Column(name = "경력구분", length = 2)
    private String careerType;

    @Column(name = "비밀번호", length = 20)
    private String password;

    @Column(name = "재직구분", length = 4)
    private String employmentType;

    @Column(name = "연결사원코드", length = 20)
    private String linkedEmployeeCode;

    @Column(name = "사진파일명", length = 100)
    private String photoFileName;

    @Column(name = "수수료등급")
    private Integer commissionGrade;

    @Column(name = "자동차등급")
    private Integer autoGrade;

    @Column(name = "일반등급")
    private Integer generalGrade;

    @Column(name = "적립등급")
    private Integer accumulationGrade;

    @Column(name = "OV지급구분", length = 1)
    private String ovPaymentType;

    @Column(name = "유지등급")
    private Integer maintenanceGrade;

    @Column(name = "손보등급")
    private Integer nonLifeGrade;

    @Column(name = "손보유지등급")
    private Integer nonLifeMaintenanceGrade;

    @Column(name = "재정보증", length = 50)
    private String financialGuarantee;

    @Column(name = "지급방법", length = 50)
    private String paymentMethod;

    @Column(name = "적립비율")
    private Integer accumulationRate;

    @Column(name = "개별권한", length = 50)
    private String individualAuthority;

    @Column(name = "수수료권한", length = 50)
    private String commissionAuthority;

    @Column(name = "권한변경자", length = 50)
    private String authorityChanger;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "수수료직급코드")
    private CommissionPositionCode commissionPositionCode;

    @Column(name = "로그인유무", columnDefinition = "char(1)")
    private String loginYn;

    @Column(name = "등록자", length = 9)
    private String registrar;

    @Column(name = "수정자", length = 9)
    private String modifier;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;
}
