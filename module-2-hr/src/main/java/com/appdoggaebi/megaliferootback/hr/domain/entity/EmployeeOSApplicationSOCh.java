package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원_입사신청서요청")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeOSApplicationSOCh {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @Column(name = "등록구분", length = 10)
    private String registrationCategory;

    @Column(name = "신청자사번", length = 10)
    private String application;

    @Column(name = "신청자소속지사코드", length = 10)
    private String applicationBranchCode;

    @Column(name = "신청자소속지점코드", length = 10)
    private String applicationSubBranchCode;

    @Column(name = "입사자소속지사코드", length = 10)
    private String BranchCode;

    @Column(name = "입사자소속지점코드", length = 10)
    private String SubBranchCode;

    @Column(name = "입사자발급사원번호", length = 10)
    private String IssueEmployeeNumber;

    @Column(name = "입사자성명", length = 30)
    private String Name;

    @Column(name = "입사자주민번호앞", length = 6)
    private String ResidentNumber;

    @Column(name = "입사자주민번호뒤", length = 7)
    private String ResidentNumber2;

    @Column(name = "입사자핸드폰통신사", length = 3)
    private String colUnnamed;

    @Column(name = "입사자핸드폰국번", length = 4)
    private String colUnnamed2;

    @Column(name = "입사자핸드폰번호", length = 4)
    private String Number;

    @Column(name = "기혼여부", length = 10)
    private String Yn;

    @Column(name = "최종학력", length = 10)
    private String Education;

    @Column(name = "입사자우편번호앞", length = 6)
    private String ZipCode;

    @Column(name = "입사자주소1", length = 200)
    private String Address1;

    @Column(name = "입사자주소2", length = 60)
    private String Address2;

    @Column(name = "실생년월일", length = 8)
    private String BirthDate;

    @Column(name = "양력_음력", length = 1)
    private String colUnnamed3;

    @Column(name = "직책", length = 10)
    private String colUnnamed4;

    @Column(name = "경력구분", length = 10)
    private String careerCategory;

    @Column(name = "경력증명서제출방법", length = 10)
    private String careerName;

    @Column(name = "시스템사용권한", length = 10)
    private String colUnnamed5;

    @Column(name = "입사신청서제출여부", length = 1)
    private String ApplicationSubmissionYn;

    @Column(name = "위촉계약서제출여부", length = 1)
    private String commission2ContractSubmissionYn;

    @Column(name = "탐스권한부여신청여부", length = 1)
    private String ApplicationYn;

    @Column(name = "개인신용정보동의서제출여부", length = 1)
    private String InfoConsentSubmissionYn;

    @Column(name = "신분증사본제출여부", length = 1)
    private String SubmissionYn;

    @Column(name = "특별위촉신청여부", length = 1)
    private String ByCommission2ApplicationYn;

    @Column(name = "특별위촉신청자입보여부", length = 1)
    private String ByCommission2ApplicationYn2;

    @Column(name = "생명보험등록여부", length = 1)
    private String NameInsuranceRegistrationYn;

    @Column(name = "손해보험등록여부", length = 1)
    private String InsuranceRegistrationYn;

    @Column(name = "제3보험등록여부", length = 1)
    private String col3InsuranceRegistrationYn;

    @Column(name = "생보자격", length = 10)
    private String Qualification;

    @Column(name = "손보자격", length = 10)
    private String Qualification2;

    @Column(name = "변액자격", length = 10)
    private String variableQualification;

    @Column(name = "변액번호", length = 30)
    private String variableNumber;

    @Column(name = "변액일자", length = 8)
    private String variableDate;

    @Column(name = "처리상태", length = 10)
    private String processingStatus;

    @Column(name = "승인처리사원번호", length = 10)
    private String ProcessingEmployeeNumber;

    @Column(name = "승인처리일자", length = 8)
    private String ProcessDate;

    @Column(name = "승인거부사유", length = 50)
    private String colUnnamed6;

    @Column(name = "논리삭제여부", length = 1)
    private String logicalDeleteYn;

    @Column(name = "삭제자사번", length = 10)
    private String colUnnamed7;

    @Column(name = "이메일", length = 100)
    private String email;

    @Column(name = "특이사항", length = 200)
    private String Matter;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}