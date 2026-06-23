package com.appdoggaebi.megaliferootback.contract.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.IdClass;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.io.Serializable;

@Entity
@Table(name = "RAW2_한화손보_환급2")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HanwhaNonLifeHG2.Id.class)
public class Raw2HanwhaNonLifeHG2 {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "사용인번호", length = 50)
    private String agentNumber;

    @jakarta.persistence.Id
    @Column(name = "수당수혜직원번호", length = 50)
    private String Number;

    @jakarta.persistence.Id
    @Column(name = "직원명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "환수사유명", length = 50)
    private String refundName;

    @jakarta.persistence.Id
    @Column(name = "환수사유발생일자", length = 50)
    private String refundDateValue;

    @jakarta.persistence.Id
    @Column(name = "소속기관", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "환수마감년월", length = 50)
    private String refundClosingMonth;

    @jakarta.persistence.Id
    @Column(name = "보험종목코드", length = 50)
    private String insuranceCode;

    @jakarta.persistence.Id
    @Column(name = "담보코드", length = 50)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "담보명", length = 50)
    private String Name2;

    @jakarta.persistence.Id
    @Column(name = "담보순번", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "납입주기코드", length = 50)
    private String paymentCycleCode;

    @jakarta.persistence.Id
    @Column(name = "보험시기", length = 50)
    private String insurance;

    @jakarta.persistence.Id
    @Column(name = "납입기간코드", length = 50)
    private String Code2;

    @jakarta.persistence.Id
    @Column(name = "종별코드", length = 50)
    private String ByCode;

    @jakarta.persistence.Id
    @Column(name = "납입횟수")
    private Long colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "장기신계약환산실적")
    private Long ContractConversionPerformance2;

    @jakarta.persistence.Id
    @Column(name = "경과월수")
    private Long colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "환수방법코드", length = 50)
    private String refundCode;

    @jakarta.persistence.Id
    @Column(name = "환수방법명", length = 50)
    private String refundName2;

    @jakarta.persistence.Id
    @Column(name = "비례수당구분코드", length = 50)
    private String CategoryCode;

    @jakarta.persistence.Id
    @Column(name = "비례수당구분명", length = 50)
    private String CategoryName;

    @jakarta.persistence.Id
    @Column(name = "수당발생순번", length = 50)
    private String colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "영수보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "초회영수보험료")
    private Long Premium2;

    @jakarta.persistence.Id
    @Column(name = "기지급수당금액")
    private Long PaymentAllowanceAmount;

    @jakarta.persistence.Id
    @Column(name = "환수율", length = 50)
    private String refundRate;

    @jakarta.persistence.Id
    @Column(name = "환수금액")
    private Long refundAmount;

    @jakarta.persistence.Id
    @Column(name = "환급금액")
    private Long Amount;

    @jakarta.persistence.Id
    @Column(name = "환수발생일자", length = 50)
    private String refundDateValue2;

    @jakarta.persistence.Id
    @Column(name = "사용인명", length = 50)
    private String agentName;

    @jakarta.persistence.Id
    @Column(name = "취급자영업속성", length = 50)
    private String colUnnamed6;

    @jakarta.persistence.Id
    @Column(name = "장기수당그룹코드", length = 50)
    private String Code3;

    @jakarta.persistence.Id
    @Column(name = "실제환수발생일자", length = 50)
    private String refundDateValueAlt;

    @jakarta.persistence.Id
    @Column(name = "모집자코드", length = 50)
    private String recruiterCode;

    @jakarta.persistence.Id
    @Column(name = "모집자영업속성", length = 50)
    private String recruiter;

    @jakarta.persistence.Id
    @Column(name = "보험종목명", length = 50)
    private String insuranceName;

    @jakarta.persistence.Id
    @Column(name = "초회환산")
    private Long Conversion;

    @jakarta.persistence.Id
    @Column(name = "직전환산")
    private Long Conversion2;

    @jakarta.persistence.Id
    @Column(name = "최종환산")
    private Long Conversion3;

    @jakarta.persistence.Id
    @Column(name = "환수제외여부", length = 50)
    private String refundYn;

    @jakarta.persistence.Id
    @Column(name = "환수제외사유", length = 50)
    private String refund;

    @jakarta.persistence.Id
    @Column(name = "영업상태코드", length = 50)
    private String StatusCode;

    @jakarta.persistence.Id
    @Column(name = "영업상태", length = 50)
    private String Status;

    @jakarta.persistence.Id
    @Column(name = "퇴사일자", length = 50)
    private String DateValue;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String agentNumber;
        private String Number;
        private String Name;
        private String refundName;
        private String refundDateValue;
        private String colUnnamed;
        private String refundClosingMonth;
        private String insuranceCode;
        private String Code;
        private String Name2;
        private String colUnnamed2;
        private String paymentCycleCode;
        private String insurance;
        private String Code2;
        private String ByCode;
        private Long colUnnamed3;
        private Long ContractConversionPerformance2;
        private Long colUnnamed4;
        private String refundCode;
        private String refundName2;
        private String CategoryCode;
        private String CategoryName;
        private String colUnnamed5;
        private Long Premium;
        private Long Premium2;
        private Long PaymentAllowanceAmount;
        private String refundRate;
        private Long refundAmount;
        private Long Amount;
        private String refundDateValue2;
        private String agentName;
        private String colUnnamed6;
        private String Code3;
        private String refundDateValueAlt;
        private String recruiterCode;
        private String recruiter;
        private String insuranceName;
        private Long Conversion;
        private Long Conversion2;
        private Long Conversion3;
        private String refundYn;
        private String refund;
        private String StatusCode;
        private String Status;
        private String DateValue;
    }
}