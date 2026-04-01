package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원_내근상세정보")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeNGDetailInfo {

    @Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "휴직기간_시작일", length = 8)
    private String colUnnamed;

    @Column(name = "휴직기간_종료일", length = 8)
    private String colUnnamed2;

    @Column(name = "휴직사유", length = 100)
    private String colUnnamed3;

    @Column(name = "형태", length = 2)
    private String colUnnamed4;

    @Column(name = "직군코드", length = 2)
    private String jobGroupCode;

    @Column(name = "승진직급코드", length = 2)
    private String PositionGradeCode;

    @Column(name = "승진일자", length = 8)
    private String DateValue;

    @Column(name = "계약기간1_시작일", length = 8)
    private String contract1;

    @Column(name = "계약기간1_종료일", length = 8)
    private String contract12;

    @Column(name = "계약기간1_재계약일", length = 8)
    private String contract1_Contract;

    @Column(name = "계약기간2_시작일", length = 8)
    private String contract2;

    @Column(name = "계약기간2_종료일", length = 8)
    private String contract22;

    @Column(name = "계약기간2_재계약일", length = 8)
    private String contract2_Contract;

    @Column(name = "계약기간3_시작일", length = 8)
    private String contract3;

    @Column(name = "계약기간3_종료일", length = 8)
    private String contract32;

    @Column(name = "계약기간3_재계약일", length = 8)
    private String contract3_Contract;

    @Column(name = "정규직전환일", length = 8)
    private String colUnnamed5;

    @Column(name = "급여")
    private Long salary;

    @Column(name = "구비서류_윤리준법서약서", length = 1)
    private String Document;

    @Column(name = "구비서류_보안서약서", length = 1)
    private String Document2;

    @Column(name = "구비서류_메가넷권한생성신청서", length = 1)
    private String Document_MegaApplication;

    @Column(name = "구비서류_주민등록등본", length = 1)
    private String Document_Registration;

    @Column(name = "구비서류_자격증사본", length = 1)
    private String Document_Qualification;

    @Column(name = "구비서류_최종학력증명서", length = 1)
    private String Document_EducationName;

    @Column(name = "구비서류_회사정보서약서", length = 1)
    private String Document_Info;

    @Column(name = "구비서류_원천징수영수증", length = 1)
    private String Document_WithholdingCollection2Receipt;

    @Column(name = "구비서류_개인정보처리동의서", length = 1)
    private String Document_PrivacyInfoProcessingConsent;

    @Column(name = "구비서류_근로계약서", length = 1)
    private String Document_Contract;

    @Column(name = "구비서류_급여항목엑셀파일", length = 1)
    private String Document_SalaryItem;

    @Column(name = "구비서류_차량등록증", length = 1)
    private String Document_Registration2;

    @Column(name = "구비서류_가족관계증명서", length = 1)
    private String Document_FamilyRelationName;

    @Column(name = "구비서류_장애인증명서", length = 1)
    private String Document_Name;

    @Column(name = "최종학교", length = 50)
    private String colUnnamed6;

    @Column(name = "전공", length = 50)
    private String colUnnamed7;

    @Column(name = "결재사원코드", length = 10)
    private String employeeCodeAlt;

    @Column(name = "승진예정일", length = 8)
    private String colUnnamed8;

    @Column(name = "최종경력회사", length = 50)
    private String finalCareer;

    @Column(name = "경력기간_시작일", length = 8)
    private String career;

    @Column(name = "경력기간_종료일", length = 8)
    private String career2;

    @Column(name = "법인급여코드", length = 10)
    private String SalaryCode;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}