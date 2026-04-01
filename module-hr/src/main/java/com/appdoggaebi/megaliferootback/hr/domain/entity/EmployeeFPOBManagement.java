package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_FP입보관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeFPOBManagement.Id.class)
public class EmployeeFPOBManagement {

    @jakarta.persistence.Id
    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "사원명", length = 30)
    private String employeeName;

    @Column(name = "소속지점코드", length = 10)
    private String SubBranchCode;

    @Column(name = "주민번호", length = 20)
    private String residentNumber;

    @Column(name = "전화번호", length = 25)
    private String phoneNumber;

    @Column(name = "가입방식", length = 10)
    private String colUnnamed;

    @Column(name = "신용조회동의여부", length = 1)
    private String ConsentYn;

    @Column(name = "위임장여부", length = 1)
    private String Yn;

    @Column(name = "신청가입금액")
    private Long applicationAmount;

    @Column(name = "사서함번호", length = 30)
    private String Number;

    @Column(name = "증권번호", length = 30)
    private String policyNumber;

    @Column(name = "증서번호", length = 30)
    private String Number2;

    @Column(name = "보험시작일", length = 8)
    private String insurance;

    @Column(name = "보험종료일", length = 8)
    private String insurance2;

    @Column(name = "계약시작일", length = 8)
    private String contract;

    @Column(name = "계약종료일", length = 8)
    private String contract2;

    @Column(name = "입금여부", length = 1)
    private String Yn2;

    @Column(name = "입금일자", length = 8)
    private String DateValue;

    @Column(name = "입금자명", length = 80)
    private String Name;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "공제금액")
    private Long deductionAmount;

    @Column(name = "공제년월", length = 6)
    private String deduction;

    @Column(name = "적립금한도")
    private Long accumulation;

    @Column(name = "증액일자", length = 8)
    private String DateValue2;

    @Column(name = "증액금액")
    private Long Amount;

    @Column(name = "감액일자", length = 8)
    private String DateValue3;

    @Column(name = "감액금액")
    private Long Amount2;

    @Column(name = "가입가능여부", length = 1)
    private String Yn3;

    @Column(name = "KCB신용등급", length = 10)
    private String kCBGrade;

    @Column(name = "불능사유", length = 80)
    private String colUnnamed2;

    @Column(name = "타사가입내역", length = 80)
    private String Detail2;

    @Column(name = "가입가능금액")
    private Long Amount3;

    @Column(name = "가능조건", length = 50)
    private String colUnnamed3;

    @Column(name = "가입금액")
    private Long Amount4;

    @Column(name = "심사상태", length = 10)
    private String Status;

    @Column(name = "송금상태", length = 10)
    private String Status2;

    @Column(name = "송금월", length = 6)
    private String colUnnamed4;

    @Column(name = "보험상태", length = 10)
    private String insuranceStatus;

    @Column(name = "최종청구일자", length = 8)
    private String DateValue4;

    @Column(name = "갱신일자", length = 8)
    private String DateValue5;

    @Column(name = "인정금액")
    private Long Amount5;

    @Column(name = "연대보증인1", length = 50)
    private String Guarantee1;

    @Column(name = "연대보증인2", length = 50)
    private String Guarantee2;

    @Column(name = "연대보증인3", length = 50)
    private String Guarantee3;

    @Column(name = "비고1", length = 100)
    private String remarks1;

    @Column(name = "비고2", length = 100)
    private String remarks2;

    @Column(name = "서울보증한도")
    private Long Guarantee;

    @Column(name = "보증보험조회동의", length = 1)
    private String guaranteeInsuranceConsent;

    @Column(name = "보증보험동의일자", length = 8)
    private String guaranteeInsuranceConsentDateValue;

    @Column(name = "APP동의일자", length = 8)
    private String aPPConsentDateValue;

    @Column(name = "등록자ID", length = 10)
    private String registrarID;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정자ID", length = 10)
    private String modifierID;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String requestDate;
        private String employeeCode;
        private Long serialNumber;
    }
}