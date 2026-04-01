package com.appdoggaebi.megaliferootback.auto.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "자동차_계약마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class AutoContractMaster {

    @Id
    @Column(name = "계약번호")
    private Long contractNumber;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "차량번호", length = 30)
    private String vehicleNumber;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "증권번호", length = 80)
    private String policyNumber;

    @Column(name = "보험종목", length = 50)
    private String insurance;

    @Column(name = "보험시작일자", length = 10)
    private String insuranceStartDate;

    @Column(name = "보험종료일자", length = 10)
    private String insuranceEndDate;

    @Column(name = "피보험자번호", length = 15)
    private String insuredNumber;

    @Column(name = "피보험자명", length = 100)
    private String insuredName;

    @Column(name = "수금사원코드", length = 15)
    private String collectionEmployeeCode;

    @Column(name = "설계사원코드", length = 15)
    private String designEmployeeCode;

    @Column(name = "계약상태", length = 20)
    private String contractStatus;

    @Column(name = "이전계약사", length = 10)
    private String previousInsuranceCompany;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "초회보험료")
    private Long firstPremium;

    @Column(name = "최종보험료")
    private Long finalPremium;

    @Column(name = "납입방법", length = 10)
    private String paymentMethod;

    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @Column(name = "물건구분", length = 10)
    private String objectCategory;

    @Column(name = "인수구분", length = 30)
    private String acquisitionCategory;

    @Column(name = "보종", length = 20)
    private String insuranceType;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "차량구분", length = 30)
    private String vehicleCategory;

    @Column(name = "년도", length = 6)
    private String year;

    @Column(name = "차량분기", length = 20)
    private String vehicleQuarter;

    @Column(name = "차량코드", length = 12)
    private String vehicleCode;

    @Column(name = "등급", length = 12)
    private String grade;

    @Column(name = "CC", length = 20)
    private String cc;

    @Column(name = "톤탑승자수", length = 15)
    private String tonPassengerCount;

    @Column(name = "연식", length = 10)
    private String modelYear;

    @Column(name = "차종코드", length = 12)
    private String vehicleModelCode;

    @Column(name = "차량명", length = 100)
    private String vehicleName;

    @Column(name = "차량기본특별요율", length = 100)
    private String vehicleSpecialRate;

    @Column(name = "차량가액")
    private Long vehicleValue;

    @Column(name = "부속품가액")
    private Long accessoryValue;

    @Column(name = "차량합계")
    private Long vehicleTotal;

    @Column(name = "일부가액")
    private Long partialValue;

    @Column(name = "연령한정", length = 12)
    private String ageLimit;

    @Column(name = "운전자한정", length = 12)
    private String driverLimit;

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
    private String propertySurcharge;

    @Column(name = "자필서명일", length = 10)
    private String handwrittenSignatureDate;

    @Column(name = "마일리지적용", length = 1)
    private String mileageApplyYn;

    @Column(name = "마일리지할인", length = 12)
    private String mileageDiscount;

    @Column(name = "연간주행거리", length = 12)
    private String annualMileage;

    @Column(name = "현재주행거리", length = 12)
    private String currentMileage;

    @Column(name = "블랙박스할인", length = 1)
    private String blackboxDiscountYn;

    @Column(name = "주행거리할인", length = 1)
    private String mileageDiscountYn;

    @Column(name = "긴급출동", length = 1)
    private String emergencyDispatchYn;

    @Column(name = "법적비용", length = 1)
    private String legalExpense;

    @Column(name = "지정1인번호", length = 50)
    private String col1Number;

    @Column(name = "최저운전자번호", length = 50)
    private String minimumDriverNumber;

    @Column(name = "배우자번호", length = 50)
    private String spouseNumber;

    @Column(name = "지정1인명", length = 100)
    private String col1Name;

    @Column(name = "최저운전자명", length = 100)
    private String minimumDriverName;

    @Column(name = "배우자명", length = 100)
    private String spouseName;

    @Column(name = "피보험자HP", length = 20)
    private String insuredHP;

    @Column(name = "피보험자TEL", length = 20)
    private String insuredTEL;

    @Column(name = "계약자관계", length = 10)
    private String contractor;

    @Column(name = "지정1인관계", length = 10)
    private String col1;

    @Column(name = "피보험자전자주소", length = 100)
    private String insured;

    @Column(name = "피보험자우편번호", length = 10)
    private String insuredZipCode;

    @Column(name = "피보험자주소", length = 200)
    private String insured2;

    @Column(name = "피보험자상세주소", length = 200)
    private String insuredDetail;

    @Column(name = "계약자명", length = 100)
    private String contractorName;

    @Column(name = "계약자HP", length = 20)
    private String contractorHP;

    @Column(name = "계약자TEL", length = 20)
    private String contractorTEL;

    @Column(name = "계약자전자주소", length = 100)
    private String contractor2;

    @Column(name = "계약자은행코드", length = 10)
    private String contractorBankCode;

    @Column(name = "계약자계좌번호", length = 50)
    private String contractorAccountNumber;

    @Column(name = "가상계좌은행코드", length = 10)
    private String virtualAccountBankCode;

    @Column(name = "가상계좌번호", length = 50)
    private String virtualAccountNumber;

    @Column(name = "계약자우편번호", length = 10)
    private String contractorZipCode;

    @Column(name = "계약자주소", length = 200)
    private String contractor3;

    @Column(name = "계약자상세주소", length = 200)
    private String contractorDetail;

    @Column(name = "계약자주민번호", length = 20)
    private String contractorResidentNumber;

    @Column(name = "기타사항", length = 300)
    private String etcMatter;

    @Column(name = "이관구분", length = 30)
    private String transferCategory;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Column(name = "수정사원코드", columnDefinition = "nchar(15)")
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}
