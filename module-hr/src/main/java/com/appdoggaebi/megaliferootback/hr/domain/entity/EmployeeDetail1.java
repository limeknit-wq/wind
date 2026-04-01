package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_상세1")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeDetail1 {

    @Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "본적", length = 80)
    private String colUnnamed;

    @Column(name = "직통전화", length = 20)
    private String Telephone;

    @Column(name = "전화번호1", length = 20)
    private String phoneNumber1;

    @Column(name = "전화번호2", length = 4)
    private String phoneNumber2;

    @Column(name = "전화번호3", length = 4)
    private String phoneNumber3;

    @Column(name = "휴대전화", length = 20)
    private String Telephone2;

    @Column(name = "휴대전화1", length = 20)
    private String Telephone1;

    @Column(name = "휴대전화2", length = 4)
    private String Telephone22;

    @Column(name = "휴대전화3", length = 4)
    private String Telephone3;

    @Column(name = "자택번호", length = 20)
    private String Number;

    @Column(name = "비상연락번호1", length = 20)
    private String Number1;

    @Column(name = "비상연락번호2", length = 4)
    private String Number2;

    @Column(name = "비상연락번호3", length = 4)
    private String Number3;

    @Column(name = "생년월일", length = 8)
    private String birthDate;

    @Column(name = "음양력구분_HU48", length = 1)
    private String Category_HU48;

    @Column(name = "취미", length = 100)
    private String colUnnamed2;

    @Column(name = "특기", length = 100)
    private String colUnnamed3;

    @Column(name = "결혼여부", length = 1)
    private String Yn;

    @Column(name = "결혼기념일", length = 8)
    private String colUnnamed4;

    @Column(name = "가족남")
    private Integer family;

    @Column(name = "가족녀")
    private Integer family2;

    @Column(name = "가족째")
    private Integer family3;

    @Column(name = "주택구분_HU03", length = 10)
    private String Category_HU03;

    @Column(name = "종교구분_HU55", length = 10)
    private String Category_HU55;

    @Column(name = "신장")
    private Integer colUnnamed5;

    @Column(name = "체중")
    private Integer colUnnamed6;

    @Column(name = "좌시력", precision = 2, scale = 1)
    private BigDecimal colUnnamed7;

    @Column(name = "우시력", precision = 2, scale = 1)
    private BigDecimal colUnnamed8;

    @Column(name = "영업형태", length = 30)
    private String colUnnamed9;

    @Column(name = "소득구분", length = 30)
    private String Category;

    @Column(name = "보훈취업형태_HU67", length = 10)
    private String HU67;

    @Column(name = "추천인명", length = 20)
    private String Name;

    @Column(name = "추천인관계", length = 50)
    private String colUnnamed10;

    @Column(name = "특기사항", length = 500)
    private String Matter;

    @Column(name = "주차비공제")
    private Long Deduction;

    @Column(name = "사우회비")
    private Long colUnnamed11;

    @Column(name = "보험경력", length = 10)
    private String insuranceCareer;

    @Column(name = "경력증명서제출일", length = 8)
    private String careerName;

    @Column(name = "생보유자격여부", length = 1)
    private String RetentionQualificationYn;

    @Column(name = "손보유자격여부", length = 1)
    private String RetentionQualificationYn2;

    @Column(name = "특별위촉여부", length = 1)
    private String specialCommissionYn;

    @Column(name = "모경동여부", length = 1)
    private String Yn2;

    @Column(name = "내근여부", length = 1)
    private String Yn3;

    @Column(name = "사대보험가입여부", length = 1)
    private String InsuranceYn;

    @Column(name = "사대보험가입일자", length = 8)
    private String socialInsuranceJoinDate;

    @Column(name = "장애인여부", length = 3)
    private String Yn4;

    @Column(name = "장애인구분_HU58", length = 10)
    private String Category_HU58;

    @Column(name = "장애등급", length = 10)
    private String Grade;

    @Column(name = "장애내용", length = 100)
    private String Content;

    @Column(name = "고용촉진대상자여부", length = 1)
    private String Yn5;

    @Column(name = "특수형태근로자산재", length = 10)
    private String Asset;

    @Column(name = "도입자사번", length = 10)
    private String colUnnamed12;

    @Column(name = "도입자소속", length = 10)
    private String colUnnamed13;

    @Column(name = "개명여부", length = 1)
    private String NameYn;

    @Column(name = "개명전_사원명", length = 30)
    private String Name_EmployeeName;

    @Column(name = "윤달여부", length = 1)
    private String Yn6;

    @Column(name = "수수료지사장여부", length = 1)
    private String commissionBranchManagerYn;

    @Column(name = "연차", columnDefinition = "float")
    private Double colUnnamed14;

    @Column(name = "사용연차", columnDefinition = "float")
    private Double colUnnamed15;

    @Column(name = "복리", columnDefinition = "float")
    private Double colUnnamed16;

    @Column(name = "사용복리", columnDefinition = "float")
    private Double colUnnamed17;

    @Column(name = "외국인_체류코드", length = 100)
    private String Code;

    @Column(name = "SPIN조직코드", length = 10)
    private String sPINOrganizationCode;

    @Column(name = "분할모지점MP코드", length = 10)
    private String SubBranchCodeMPCode;

    @Column(name = "지점분할적용년월", length = 6)
    private String subBranchCode;

    @Column(name = "지점분할작업일자", length = 8)
    private String subBranchCodeWorkDate;

    @Column(name = "SPIN_점포이동상세번호")
    private Integer sPIN_StoreDetailNumber;

    @Column(name = "소득구분_근로소득", length = 1)
    private String Category2;

    @Column(name = "소득구분_사업소득", length = 1)
    private String Category_Business;

    @Column(name = "소득구분_기타소득", length = 1)
    private String Category_Etc;

    @Column(name = "소득구분_입력항목", length = 50)
    private String Category_Item;

    @Column(name = "영업게시일", length = 8)
    private String colUnnamed18;

    @Column(name = "지급방법", length = 50)
    private String payment;

    @Column(name = "적립비율")
    private Integer accumulationRate;

    @Column(name = "로그인가능여부", length = 2)
    private String Yn7;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}