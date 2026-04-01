package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_재정보증_재이관작업")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeJInfoJJOGJO.Id.class)
public class EmployeeJInfoJJOGJO {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "가입방식", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "심사상태", length = 10)
    private String Status;

    @Column(name = "가입금액")
    private Long Amount;

    @Column(name = "가입구분", length = 10)
    private String Category;

    @Column(name = "청약일", length = 8)
    private String colUnnamed2;

    @Column(name = "신용조회동의여부", length = 1)
    private String ConsentYn;

    @Column(name = "가입가능여부", length = 1)
    private String Yn;

    @Column(name = "사유", length = 10)
    private String colUnnamed3;

    @Column(name = "한도금액")
    private Long Amount2;

    @Column(name = "유효보증금액")
    private Long GuaranteeAmount;

    @Column(name = "가능금액")
    private Long Amount3;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "증권번호", length = 30)
    private String policyNumber;

    @Column(name = "증서번호", length = 30)
    private String Number;

    @Column(name = "보험시작일", length = 8)
    private String insurance;

    @Column(name = "보험종료일", length = 8)
    private String insurance2;

    @Column(name = "계약시작일", length = 8)
    private String contract;

    @Column(name = "계약종료일", length = 8)
    private String contract2;

    @Column(name = "보험계약상태", length = 10)
    private String insuranceContractStatus;

    @Column(name = "갱신일자", length = 8)
    private String DateValue;

    @Column(name = "증액일자", length = 8)
    private String DateValue2;

    @Column(name = "증액금액")
    private Long Amount4;

    @Column(name = "감액일자", length = 8)
    private String DateValue3;

    @Column(name = "감액금액")
    private Long Amount5;

    @Column(name = "인정금액")
    private Long Amount6;

    @Column(name = "첨부파일명", length = 100)
    private String attachmentFileName;

    @Column(name = "첨부파일경로", length = 200)
    private String attachmentFilePath;

    @Column(name = "연대보증인1", length = 400)
    private String Guarantee1;

    @Column(name = "연대보증인1_관계", length = 10)
    private String Guarantee12;

    @Column(name = "연대보증인1_내용", length = 10)
    private String Guarantee1_Content;

    @Column(name = "연대보증인2", length = 50)
    private String Guarantee2;

    @Column(name = "연대보증인2_관계", length = 10)
    private String Guarantee22;

    @Column(name = "연대보증인2_내용", length = 10)
    private String Guarantee2_Content;

    @Column(name = "연대보증인3", length = 50)
    private String Guarantee3;

    @Column(name = "연대보증인3_관계", length = 10)
    private String Guarantee32;

    @Column(name = "연대보증인3_내용", length = 10)
    private String Guarantee3_Content;

    @Column(name = "적립율", precision = 5, scale = 1)
    private BigDecimal accumulationRate;

    @Column(name = "보증보험_청구여부", length = 1)
    private String guaranteeInsurance_Yn;

    @Column(name = "보증보험_청구일자", length = 8)
    private String guaranteeInsurance_DateValue;

    @Column(name = "보증보험_발생년월", length = 6)
    private String guaranteeInsurance;

    @Column(name = "보증보험_최종년월", length = 6)
    private String guaranteeInsurance2;

    @Column(name = "보증보험_미환수금액")
    private Long guaranteeInsurance_UnrecoveredAmount;

    @Column(name = "보증보험_청구금액")
    private Long guaranteeInsurance_ClaimAmount;

    @Column(name = "보증보험_지급금액")
    private Long guaranteeInsurance_PaymentAmount2;

    @Column(name = "보증보험_보상완료일", length = 8)
    private String guaranteeInsurance3;

    @Column(name = "비고", length = 400)
    private String remarks;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "구_증권번호", length = 30)
    private String policyNumberAlt;

    @Column(name = "구_연대보증인", length = 100)
    private String Guarantee;

    @Column(name = "구_시작일자", length = 10)
    private String StartDate;

    @Column(name = "구_종료일자", length = 10)
    private String EndDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long serialNumber;
        private String requestDate;
        private String employeeCode;
        private String colUnnamed;
        private String registerEmployeeCode;
        private LocalDateTime registerDate;
    }
}