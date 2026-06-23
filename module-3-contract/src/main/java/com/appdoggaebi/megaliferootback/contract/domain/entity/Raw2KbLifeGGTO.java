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

@Entity
@Table(name = "RAW2_KB생명_건강특약")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class Raw2KbLifeGGTO {

    @Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @Column(name = "GA코드", length = 50)
    private String gACode;

    @Column(name = "GA명", length = 50)
    private String gAName;

    @Column(name = "모집지점코드", length = 50)
    private String SubBranchCode;

    @Column(name = "모집GA지점", length = 50)
    private String GASubBranchCode;

    @Column(name = "모집인코드", length = 50)
    private String Code;

    @Column(name = "모집인", length = 50)
    private String colUnnamed;

    @Column(name = "수금인코드", length = 50)
    private String Code2;

    @Column(name = "수금인", length = 50)
    private String colUnnamed2;

    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "특약번호", length = 30)
    private String Number;

    @Column(name = "청약일", length = 10)
    private String colUnnamed3;

    @Column(name = "성립일", length = 10)
    private String colUnnamed4;

    @Column(name = "실효소멸일", length = 10)
    private String colUnnamed5;

    @Column(name = "부활일", length = 10)
    private String colUnnamed6;

    @Column(name = "계약자", length = 100)
    private String contractor;

    @Column(name = "피보험자", length = 100)
    private String insured;

    @Column(name = "계약상태", length = 20)
    private String contractStatus;

    @Column(name = "상품명", length = 300)
    private String productName;

    @Column(name = "상품코드", length = 20)
    private String productCode;

    @Column(name = "상품군", length = 20)
    private String productGroup;

    @Column(name = "수수료타입", length = 20)
    private String commission;

    @Column(name = "대체구분", length = 20)
    private String Category;

    @Column(name = "납입주기", length = 30)
    private String paymentCycle;

    @Column(name = "납입기간", length = 20)
    private String colUnnamed7;

    @Column(name = "납입보험료")
    private Long paidPremium;

    @Column(name = "응당회차", length = 30)
    private String installmentAlt;

    @Column(name = "실입금회차", length = 30)
    private String Installment2;

    @Column(name = "입금일", length = 10)
    private String colUnnamed8;

    @Column(name = "월납환산보험료")
    private Long ConvertedPremium;

    @Column(name = "BC")
    private Long bc;

    @Column(name = "유지BC")
    private Long maintenanceBC;

    @Column(name = "BC환산")
    private Long bCConversion;

    @Column(name = "환산_초년도")
    private Long conversion_Year;

    @Column(name = "계약유지환산")
    private Long contractMaintenanceConversion;

    @Column(name = "환산_2차년도")
    private Long conversion_2Year;

    @Column(name = "환산_3차년도")
    private Long conversion_3Year;

    @Column(name = "환산_4차년도")
    private Long conversion_4Year;

    @Column(name = "당월NBC")
    private Long currentMonthNBC;

    @Column(name = "분급커미션")
    private Long colUnnamed9;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "수수료_초년도")
    private Long commission_Year;

    @Column(name = "계약유지커미션")
    private Long contractMaintenance;

    @Column(name = "수수료_2차년도")
    private Long commission_2Year;

    @Column(name = "수수료_3차년도")
    private Long commission_3Year;

    @Column(name = "수수료_4차년도")
    private Long commission_4Year;

    @Column(name = "기타RC")
    private Long etcRc;

    @Column(name = "장기수수료")
    private Long commissionAlt;

    @Column(name = "PB지급액")
    private Long pBPaymentAmount;

    @Column(name = "PI지급액")
    private Long pIPaymentAmount;

    @Column(name = "OA지급액")
    private Long oAPaymentAmount;

    @Column(name = "LTPI지급액")
    private Long lTPIPaymentAmount;

    @Column(name = "장기유지지급액")
    private Long MaintenancePaymentAmount;

    @Column(name = "건강특약특별보너스")
    private Long By;

    @Column(name = "당월수수료")
    private Long currentMonthCommission;

}