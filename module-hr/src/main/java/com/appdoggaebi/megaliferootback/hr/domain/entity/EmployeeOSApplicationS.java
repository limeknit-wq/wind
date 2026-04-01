package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_입사신청서")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeOSApplicationS.Id.class)
public class EmployeeOSApplicationS {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @jakarta.persistence.Id
    @Column(name = "입사구분", length = 2)
    private String joinType;

    @Column(name = "신청자사원코드", length = 10)
    private String applicationEmployeeCode;

    @Column(name = "입사자_직상점포코드", length = 10)
    private String DirectStoreCode;

    @Column(name = "입사자_성명", length = 30)
    private String Name;

    @Column(name = "입사자_사원코드", length = 10)
    private String EmployeeCode;

    @Column(name = "입사자_주민번호앞", length = 6)
    private String ResidentNumber;

    @Column(name = "입사자_주민번호뒤", length = 7)
    private String ResidentNumber2;

    @Column(name = "입사자_경력여부", length = 1)
    private String CareerYn;

    @Column(name = "입사자_생보경력", length = 3)
    private String Career;

    @Column(name = "입사자_손보경력", length = 3)
    private String Career2;

    @Column(name = "입사자_전직장소득", length = 3)
    private String colUnnamed;

    @Column(name = "입사자_전직장", length = 3)
    private String colUnnamed2;

    @Column(name = "입사자_직급", length = 3)
    private String PositionGrade;

    @Column(name = "입사자_직책", length = 5)
    private String colUnnamed3;

    @Column(name = "입사자_우편번호", length = 6)
    private String ZipCode;

    @Column(name = "입사자_주소", length = 200)
    private String colUnnamed4;

    @Column(name = "입사자_주소상세", length = 100)
    private String Detail;

    @Column(name = "입사자_휴대폰1", length = 3)
    private String Mobile1;

    @Column(name = "입사자_휴대폰2", length = 4)
    private String Mobile2;

    @Column(name = "입사자_휴대폰3", length = 4)
    private String Mobile3;

    @Column(name = "입사자_이메일", length = 100)
    private String Email;

    @Column(name = "입사자_은행코드", length = 20)
    private String BankCode;

    @Column(name = "입사자_예금주", length = 30)
    private String AccountHolder;

    @Column(name = "입사자_계좌번호", length = 50)
    private String AccountNumber;

    @Column(name = "입사자_출신회사", length = 50)
    private String PreviousCompany;

    @Column(name = "입사자_국적", length = 50)
    private String Nationality;

    @Column(name = "입사자_외국인여부", length = 50)
    private String ForeignerYn;

    @Column(name = "입사자_체류코드", length = 5)
    private String Code;

    @Column(name = "입사자_장애인여부", length = 50)
    private String Yn;

    @Column(name = "입사자_결혼여부", length = 50)
    private String Yn2;

    @Column(name = "소개자_사원코드", length = 10)
    private String EmployeeCode2;

    @Column(name = "멘토_사원코드", length = 10)
    private String EmployeeCode3;

    @Column(name = "멘티_인원")
    private Integer colUnnamed5;

    @Column(name = "MP_사원코드", length = 10)
    private String mP_EmployeeCode;

    @Column(name = "위촉제한_신용리스크", length = 3)
    private String commission2_Risk;

    @Column(name = "위촉제한_보증보험", length = 3)
    private String commission2_GuaranteeInsurance;

    @Column(name = "위촉제한_보험사이동", length = 3)
    private String commission2_InsuranceCompany;

    @Column(name = "위촉제한_보험업법위반", length = 3)
    private String commission2_Insurance;

    @Column(name = "위촉제한_직전년도소득", length = 3)
    private String commission2_Year;

    @Column(name = "위촉제한_본부승인", length = 3)
    private String commission2_HeadquartersCode;

    @Column(name = "위촉제한_본부승인일", length = 8)
    private String commission2_HeadquartersCode2;

    @Column(name = "특별위촉여부", length = 1)
    private String specialCommissionYn;

    @Column(name = "FPTC_구분", length = 3)
    private String fPTC_Category;

    @Column(name = "FPTC_입과일", length = 8)
    private String fPTC;

    @Column(name = "FPTC_수료일", length = 8)
    private String fPTC2;

    @Column(name = "FPTC_수료여부", length = 1)
    private String fPTC_Yn;

    @Column(name = "인터뷰일자", length = 8)
    private String DateValue;

    @Column(name = "인터뷰결과", length = 3)
    private String Result;

    @Column(name = "위촉예정일", length = 8)
    private String commission2;

    @Column(name = "시험_생보", length = 8)
    private String colUnnamed6;

    @Column(name = "시험_3보", length = 8)
    private String col3;

    @Column(name = "시험_손보", length = 8)
    private String colUnnamed7;

    @Column(name = "등록교육수료일", length = 8)
    private String registrationEducation;

    @Column(name = "등록교육수료일_생보", length = 8)
    private String registrationEducation2;

    @Column(name = "등록교육수료일_3보", length = 8)
    private String registrationEducation_3;

    @Column(name = "등록교육수료일_손보", length = 8)
    private String registrationEducation3;

    @Column(name = "생보협회_구분", length = 3)
    private String Category;

    @Column(name = "생보협회_등록일", length = 8)
    private String Registration;

    @Column(name = "손보협회_구분", length = 3)
    private String Category2;

    @Column(name = "손보협회_등록일", length = 8)
    private String Registration2;

    @Column(name = "변액합격일", length = 8)
    private String colUnnamed8;

    @Column(name = "변액합격번호", length = 30)
    private String Number;

    @Column(name = "본사승인사원코드", length = 10)
    private String headOfficeApprovalEmployeeCode;

    @Column(name = "본사승인일", length = 8)
    private String colUnnamed9;

    @Column(name = "승인상태", length = 3)
    private String Status;

    @Column(name = "인사반영여부", length = 1)
    private String Yn3;

    @Column(name = "인사반영일자")
    private LocalDateTime DateValue2;

    @Column(name = "미결사유", length = 100)
    private String colUnnamed10;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "본부승인_파일명", length = 100)
    private String headquartersCode_FileName;

    @Column(name = "본부승인_파일경로", length = 100)
    private String headquartersCode_FilePath;

    @Column(name = "위촉내신서출력일", length = 8)
    private String commission22;

    @Column(name = "위촉서류_일련번호")
    private Long commission2Document_SerialNumber;

    @Column(name = "위촉서류파일명", length = 100)
    private String commission2DocumentFileName;

    @Column(name = "위촉서류_파일경로", length = 200)
    private String commission2Document_FilePath;

    @Column(name = "입사지원서", length = 1)
    private String colUnnamed11;

    @Column(name = "면접평가표", length = 1)
    private String colUnnamed12;

    @Column(name = "학력증명서", length = 1)
    private String educationName;

    @Column(name = "경력증명서", length = 1)
    private String careerName;

    @Column(name = "원천증명서", length = 1)
    private String withholdingName;

    @Column(name = "수당지급확인서", length = 1)
    private String Payment;

    @Column(name = "협회경력사항", length = 1)
    private String CareerMatter;

    @Column(name = "유경력협회모집", length = 1)
    private String Career3;

    @Column(name = "보험연수교육이수", length = 1)
    private String insuranceEducationCompletion;

    @Column(name = "주민등록등본", length = 1)
    private String Registration3;

    @Column(name = "개인정보동의서", length = 1)
    private String privacyInfoConsent;

    @Column(name = "신용정보동의여부", length = 1)
    private String InfoConsentYn;

    @Column(name = "신용정보동의일자", length = 8)
    private String InfoConsentDateValue;

    @Column(name = "설계사자격시험", length = 1)
    private String Qualification;

    @Column(name = "통장사본", length = 1)
    private String colUnnamed13;

    @Column(name = "위촉계약서", length = 1)
    private String commission2Contract;

    @Column(name = "윤리서약서", length = 1)
    private String colUnnamed14;

    @Column(name = "보험영업지침", length = 1)
    private String insurance;

    @Column(name = "수당교육이수", length = 1)
    private String EducationCompletion;

    @Column(name = "가족개인정보동의서", length = 1)
    private String familyPrivacyInfoConsent;

    @Column(name = "미위촉퇴사적용일자", length = 8)
    private String Commission2ApplyDate;

    @Column(name = "입과월", length = 6)
    private String colUnnamed15;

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
        private String joinType;
    }
}