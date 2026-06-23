package com.appdoggaebi.megaliferootback.contract.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.math.BigDecimal;

@Entity
@Table(name = "RAW2_카디프생명_지급")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class Raw2CardifLifePayment {

    @Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @Column(name = "마감연월", length = 10)
    private String closing;

    @Column(name = "구분", length = 50)
    private String category;

    @Column(name = "타입", length = 10)
    private String colUnnamed;

    @Column(name = "조직코드", length = 20)
    private String organizationCode;

    @Column(name = "조직명", length = 100)
    private String organizationName;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "계약일", length = 10)
    private String contract;

    @Column(name = "특약상품코드", length = 50)
    private String ProductCode;

    @Column(name = "특약상품명", length = 200)
    private String ProductName;

    @Column(name = "특약별보험료")
    private Long ByPremium;

    @Column(name = "총보험료_1회보험료")
    private Long Premium_1Premium;

    @Column(name = "가입금액")
    private Long Amount;

    @Column(name = "만기년수")
    private Integer colUnnamed2;

    @Column(name = "납기년수")
    private Integer colUnnamed3;

    @Column(name = "납입주기")
    private Integer paymentCycle;

    @Column(name = "계약자명", length = 100)
    private String contractorName;

    @Column(name = "계약자연령")
    private Long contractor;

    @Column(name = "피보험자명", length = 100)
    private String insuredName;

    @Column(name = "피보험자연령")
    private Integer insured;

    @Column(name = "피보험자성별", length = 10)
    private String insuredGender;

    @Column(name = "모집인코드", length = 20)
    private String Code;

    @Column(name = "모집인명", length = 100)
    private String Name;

    @Column(name = "수금인코드", length = 20)
    private String Code2;

    @Column(name = "수금인명", length = 100)
    private String Name2;

    @Column(name = "모집지점코드", length = 20)
    private String SubBranchCode;

    @Column(name = "모집지점명", length = 100)
    private String SubBranchName;

    @Column(name = "최종납입회차")
    private Integer lastPaymentInstallment;

    @Column(name = "납입일자", length = 10)
    private String paymentDate;

    @Column(name = "지급연월", length = 10)
    private String payment;

    @Column(name = "지급구분", length = 100)
    private String paymentType;

    @Column(name = "상품별환산율_1차년", precision = 18, scale = 3)
    private BigDecimal productConversionRate_1;

    @Column(name = "상품별환산율_2차년", precision = 18, scale = 3)
    private BigDecimal productConversionRate_2;

    @Column(name = "상품별환산율_3차년", precision = 18, scale = 3)
    private BigDecimal productConversionRate_3;

    @Column(name = "CAPE_환산월초_1차년")
    private Long cAPE_Conversion_1;

    @Column(name = "CAPE_환산월초_2차년")
    private Long cAPE_Conversion_2;

    @Column(name = "CAPE_환산월초_3차년")
    private Long cAPE_Conversion_3;

    @Column(name = "CAPE_환산월초_계")
    private Long cAPE_Conversion;

    @Column(name = "계약월납수수료")
    private Long contractCommission;

    @Column(name = "계약일시납수수료")
    private Long contractCommission2;

    @Column(name = "지급계")
    private Long payment2;

    @Column(name = "보종", length = 30)
    private String insuranceType;

}