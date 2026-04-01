package com.appdoggaebi.megaliferootback.auto.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "자동차비교견적")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(AutoBGGJ.Id.class)
public class AutoBGGJ {

    @jakarta.persistence.Id
    @Column(name = "차량번호", length = 20)
    private String vehicleNumber;

    @jakarta.persistence.Id
    @Column(name = "비교견적일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "비교견적번호", length = 5)
    private String Number;

    @Column(name = "보험종목", length = 12)
    private String insurance;

    @Column(name = "보험시작일자", length = 10)
    private String insuranceStartDate;

    @Column(name = "보험종료일자", length = 10)
    private String insuranceEndDate;

    @Column(name = "피보험자번호", length = 50)
    private String insuredNumber;

    @Column(name = "피보험자명", length = 50)
    private String insuredName;

    @Column(name = "이전보험사", length = 10)
    private String InsuranceCompany;

    @Column(name = "가입경력", length = 12)
    private String Career;

    @Column(name = "법규위반", length = 12)
    private String colUnnamed;

    @Column(name = "할인할증", length = 12)
    private String colUnnamed2;

    @Column(name = "특별할증_1", length = 12)
    private String By_1;

    @Column(name = "특별할증_2", length = 12)
    private String By_2;

    @Column(name = "사고건수_3년간", length = 12)
    private String Count_3;

    @Column(name = "사고점수_1년간", length = 12)
    private String col1;

    @Column(name = "사고점수_3년간", length = 12)
    private String col3;

    @Column(name = "차량가입경력", length = 12)
    private String Career2;

    @Column(name = "그외_보유차량", length = 12)
    private String Retention;

    @Column(name = "자녀할인특약", length = 12)
    private String colUnnamed3;

    @Column(name = "자녀수", length = 12)
    private String colUnnamed4;

    @Column(name = "자녀생년월일", length = 12)
    private String BirthDate;

    @Column(name = "태아여부", length = 12)
    private String Yn;

    @Column(name = "차량구분", length = 30)
    private String Category;

    @Column(name = "년도", length = 6)
    private String year;

    @Column(name = "차량분기", length = 12)
    private String colUnnamed5;

    @Column(name = "차량코드", length = 20)
    private String Code;

    @Column(name = "등급", length = 12)
    private String grade;

    @Column(name = "CC", length = 20)
    private String cc;

    @Column(name = "톤_탑승자수", length = 15)
    private String colUnnamed6;

    @Column(name = "차종코드", length = 12)
    private String Code2;

    @Column(name = "연식", length = 10)
    private String colUnnamed7;

    @Column(name = "차량명", length = 50)
    private String vehicleName;

    @Column(name = "차량가액")
    private Long vehicleValue;

    @Column(name = "부속품가액")
    private Long colUnnamed8;

    @Column(name = "차량합계")
    private Long Total;

    @Column(name = "일부가액")
    private Long colUnnamed9;

    @Column(name = "구입형태", length = 12)
    private String colUnnamed10;

    @Column(name = "연료형태", length = 5)
    private String colUnnamed11;

    @Column(name = "고가수리비", length = 5)
    private String colUnnamed12;

    @Column(name = "지정1인번호", length = 20)
    private String col1Number;

    @Column(name = "지정1인명", length = 50)
    private String col1Name;

    @Column(name = "최저운전자번호", length = 20)
    private String Number2;

    @Column(name = "최저운전자명", length = 50)
    private String Name;

    @Column(name = "배우자번호", length = 20)
    private String Number3;

    @Column(name = "배우자명", length = 50)
    private String Name2;

    @Column(name = "담당", length = 12)
    private String colUnnamed13;

    @Column(name = "업무", length = 50)
    private String colUnnamed14;

    @Column(name = "설계상태", length = 12)
    private String Status;

    @Column(name = "선택회사", length = 10)
    private String colUnnamed15;

    @Column(name = "재상담예약일", length = 5)
    private String colUnnamed16;

    @Column(name = "재상담예약시", length = 5)
    private String colUnnamed17;

    @Column(name = "설계번호", length = 15)
    private String Number4;

    @Column(name = "입력일시", length = 20)
    private String colUnnamed18;

    @Column(name = "사전동의", length = 12)
    private String consentAlt;

    @Column(name = "동의회사", length = 10)
    private String consent;

    @Column(name = "동의일자", length = 10)
    private String consentDateValue;

    @Column(name = "동의번호", length = 20)
    private String consentNumber;

    @Column(name = "기타", length = 100)
    private String etc;

    @Column(name = "수금사원코드", length = 15)
    private String collectionEmployeeCode;

    @Column(name = "연령한정", length = 12)
    private String colUnnamed19;

    @Column(name = "운전자한정", length = 12)
    private String colUnnamed20;

    @Column(name = "대인2", length = 12)
    private String personalInjury2;

    @Column(name = "대물배상", length = 12)
    private String propertyDamage;

    @Column(name = "자손자상", length = 12)
    private String ownInjury;

    @Column(name = "무보험차", length = 12)
    private String uninsured;

    @Column(name = "자차손해", length = 12)
    private String ownVehicle;

    @Column(name = "물적할증", length = 12)
    private String colUnnamed21;

    @Column(name = "긴급출동", length = 12)
    private String colUnnamed22;

    @Column(name = "마일리지할인", length = 12)
    private String colUnnamed23;

    @Column(name = "연간주행거리", length = 12)
    private String colUnnamed24;

    @Column(name = "현재주행거리", length = 12)
    private String colUnnamed25;

    @Column(name = "분납", length = 12)
    private String colUnnamed26;

    @Column(name = "갱신구분", length = 10)
    private String Category2;

    @Column(name = "직전3년가입경력", length = 5)
    private String col3Career;

    @Column(name = "자사갱신여부", length = 20)
    private String RenewalYn;

    @Column(name = "법규위반횟수", length = 20)
    private String colUnnamed27;

    @Column(name = "그외사고여부", length = 1)
    private String Yn2;

    @Column(name = "종교단체할인", length = 1)
    private String colUnnamed28;

    @Column(name = "UBI안전운전할인종류", length = 10)
    private String uBIKind;

    @Column(name = "티맵운전할인", length = 3)
    private String colUnnamed29;

    @Column(name = "지정1인과의관계", length = 10)
    private String col12;

    @Column(name = "현대_월별안전운전점수_선할인_대상여부", length = 1)
    private String Monthly__Yn;

    @Column(name = "사고건수_3년간2", length = 12)
    private String Count_32;

    @Column(name = "차량등록일", length = 8)
    private String Registration;

    @Column(name = "동일증권여부", length = 1)
    private String Yn3;

    @Column(name = "무사고갱신요율", length = 1)
    private String Rate;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String vehicleNumber;
        private String DateValue;
        private String Number;
    }
}