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
import java.math.BigDecimal;

@Entity
@Table(name = "RAW2_한화손보_통합수수료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HanwhaNonLifeTHCommission.Id.class)
public class Raw2HanwhaNonLifeTHCommission {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "수당수혜직원번호", length = 30)
    private String Number;

    @jakarta.persistence.Id
    @Column(name = "직원명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "수입보험료발생순번", length = 30)
    private String Premium;

    @jakarta.persistence.Id
    @Column(name = "보험종목코드", length = 50)
    private String insuranceCode;

    @jakarta.persistence.Id
    @Column(name = "보험종목명", length = 50)
    private String insuranceName;

    @jakarta.persistence.Id
    @Column(name = "차량번호", length = 50)
    private String vehicleNumber;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 100)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "피보험자", length = 100)
    private String insured;

    @jakarta.persistence.Id
    @Column(name = "수납일자", length = 20)
    private String collectionDate;

    @jakarta.persistence.Id
    @Column(name = "입금원인코드", length = 30)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "입금원인코드명", length = 100)
    private String CodeName;

    @jakarta.persistence.Id
    @Column(name = "입금세부원인코드", length = 30)
    private String Code2;

    @jakarta.persistence.Id
    @Column(name = "입금세부원인코드명", length = 100)
    private String CodeName2;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "납입주기코드", length = 20)
    private String paymentCycleCode;

    @jakarta.persistence.Id
    @Column(name = "납입기간", length = 30)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "납입기간코드", length = 50)
    private String Code3;

    @jakarta.persistence.Id
    @Column(name = "실납입기간", length = 20)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "만기구분코드", length = 50)
    private String CategoryCode;

    @jakarta.persistence.Id
    @Column(name = "만기", length = 50)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "만기코드", length = 50)
    private String Code4;

    @jakarta.persistence.Id
    @Column(name = "실만기기간", length = 20)
    private String colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "최종계약상태코드", length = 50)
    private String ContractStatusCode;

    @jakarta.persistence.Id
    @Column(name = "계약상태코드명", length = 50)
    private String contractStatusCodeName;

    @jakarta.persistence.Id
    @Column(name = "보험시기", length = 30)
    private String insurance;

    @jakarta.persistence.Id
    @Column(name = "보험종기", length = 30)
    private String insurance2;

    @jakarta.persistence.Id
    @Column(name = "비례수당구분코드", length = 50)
    private String CategoryCode2;

    @jakarta.persistence.Id
    @Column(name = "비례수당구분코드명", length = 50)
    private String CategoryCodeName;

    @jakarta.persistence.Id
    @Column(name = "사용인번호", length = 50)
    private String agentNumber;

    @jakarta.persistence.Id
    @Column(name = "사용인명", length = 100)
    private String agentName;

    @jakarta.persistence.Id
    @Column(name = "보장보험료")
    private Long Premium2;

    @jakarta.persistence.Id
    @Column(name = "적립보험료")
    private Long accumulationPremium;

    @jakarta.persistence.Id
    @Column(name = "보장성환산율", precision = 18, scale = 3)
    private BigDecimal ConversionRate;

    @jakarta.persistence.Id
    @Column(name = "적립성환산율", precision = 18, scale = 3)
    private BigDecimal accumulationConversionRate;

    @jakarta.persistence.Id
    @Column(name = "보장성환산보험료")
    private Long ConvertedPremium;

    @jakarta.persistence.Id
    @Column(name = "적립성환산보험료")
    private Long accumulationConvertedPremium;

    @jakarta.persistence.Id
    @Column(name = "수수료")
    private Long commission;

    @jakarta.persistence.Id
    @Column(name = "담보코드", length = 100)
    private String Code5;

    @jakarta.persistence.Id
    @Column(name = "담보코드명", length = 50)
    private String CodeName3;

    @jakarta.persistence.Id
    @Column(name = "담보순번", length = 20)
    private String colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "인수등급코드", length = 30)
    private String GradeCode;

    @jakarta.persistence.Id
    @Column(name = "인수등급코드명", length = 100)
    private String GradeCodeName;

    @jakarta.persistence.Id
    @Column(name = "영수보험료")
    private Long Premium3;

    @jakarta.persistence.Id
    @Column(name = "장기수당그룹코드", length = 50)
    private String Code6;

    @jakarta.persistence.Id
    @Column(name = "계상일자", length = 20)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "자차인수등급명", length = 100)
    private String ownVehicleGradeName;

    @jakarta.persistence.Id
    @Column(name = "일반공동물건코드", length = 50)
    private String Code7;

    @jakarta.persistence.Id
    @Column(name = "일반공동물건명", length = 100)
    private String Name2;

    @jakarta.persistence.Id
    @Column(name = "금종구분코드", length = 50)
    private String CategoryCode3;

    @jakarta.persistence.Id
    @Column(name = "금종구분코드명", length = 100)
    private String CategoryCodeName2;

    @jakarta.persistence.Id
    @Column(name = "영수경로구분코드", length = 50)
    private String CategoryCode4;

    @jakarta.persistence.Id
    @Column(name = "영수경로구분코드명", length = 100)
    private String CategoryCodeName3;

    @jakarta.persistence.Id
    @Column(name = "응당연체구분코드", length = 50)
    private String OverdueCategoryCode;

    @jakarta.persistence.Id
    @Column(name = "응당연체구분코드명", length = 100)
    private String OverdueCategoryCodeName;

    @jakarta.persistence.Id
    @Column(name = "실손담보보험료")
    private Long Premium4;

    @jakarta.persistence.Id
    @Column(name = "실손담보환산보험료")
    private Long ConvertedPremium2;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String Number;
        private String Name;
        private String policyNumber;
        private String Premium;
        private String insuranceCode;
        private String insuranceName;
        private String vehicleNumber;
        private String contractorName;
        private String insured;
        private String collectionDate;
        private String Code;
        private String CodeName;
        private String Code2;
        private String CodeName2;
        private Integer paymentInstallment;
        private String paymentCycleCode;
        private String colUnnamed;
        private String Code3;
        private String colUnnamed2;
        private String CategoryCode;
        private String colUnnamed3;
        private String Code4;
        private String colUnnamed4;
        private String ContractStatusCode;
        private String contractStatusCodeName;
        private String insurance;
        private String insurance2;
        private String CategoryCode2;
        private String CategoryCodeName;
        private String agentNumber;
        private String agentName;
        private Long Premium2;
        private Long accumulationPremium;
        private BigDecimal ConversionRate;
        private BigDecimal accumulationConversionRate;
        private Long ConvertedPremium;
        private Long accumulationConvertedPremium;
        private Long commission;
        private String Code5;
        private String CodeName3;
        private String colUnnamed5;
        private String GradeCode;
        private String GradeCodeName;
        private Long Premium3;
        private String Code6;
        private String DateValue;
        private String ownVehicleGradeName;
        private String Code7;
        private String Name2;
        private String CategoryCode3;
        private String CategoryCodeName2;
        private String CategoryCode4;
        private String CategoryCodeName3;
        private String OverdueCategoryCode;
        private String OverdueCategoryCodeName;
        private Long Premium4;
        private Long ConvertedPremium2;
    }
}