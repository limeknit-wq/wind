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
@Table(name = "RAW2_KB생명_건별데이터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class Raw2KbLifePerCaseDOT {

    @Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @Column(name = "GA코드", length = 50)
    private String gACode;

    @Column(name = "GA명", length = 50)
    private String gAName;

    @Column(name = "모집지점코드", length = 50)
    private String SubBranchCode;

    @Column(name = "모집지점", length = 50)
    private String SubBranchCode2;

    @Column(name = "모집인코드", length = 50)
    private String Code;

    @Column(name = "모집인", length = 50)
    private String colUnnamed;

    @Column(name = "수금인코드", length = 50)
    private String Code2;

    @Column(name = "수금인", length = 50)
    private String colUnnamed2;

    @Column(name = "계약자", length = 100)
    private String contractor;

    @Column(name = "피보험자", length = 100)
    private String insured;

    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "계약일", length = 10)
    private String contract;

    @Column(name = "성립일", length = 10)
    private String colUnnamed3;

    @Column(name = "소멸일자", length = 10)
    private String expiryDate;

    @Column(name = "부활일자", length = 10)
    private String DateValue;

    @Column(name = "계약상태", length = 20)
    private String contractStatus;

    @Column(name = "상품코드", length = 20)
    private String productCode;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "상품분류", length = 20)
    private String productClassification;

    @Column(name = "수수료타입", length = 20)
    private String commission;

    @Column(name = "대체구분", length = 20)
    private String Category;

    @Column(name = "납입방법", length = 10)
    private String paymentMethod;

    @Column(name = "납입기간", length = 10)
    private String colUnnamed4;

    @Column(name = "응당회차")
    private Integer installmentAlt;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "입금일", length = 10)
    private String colUnnamed5;

    @Column(name = "가입금액")
    private Long Amount;

    @Column(name = "선지급개월초년도", length = 10)
    private String advancePaymentYear;

    @Column(name = "선지급개월2차년도", length = 10)
    private String advancePayment2Year;

    @Column(name = "납입보험료")
    private Long paidPremium;

    @Column(name = "월납환산보험료")
    private Long ConvertedPremium;

    @Column(name = "초년도환산성적")
    private Long YearConversion;

    @Column(name = "환산성적2차년도")
    private Long conversion2Year;

    @Column(name = "환산성적3차년도")
    private Long conversion3Year;

    @Column(name = "KB라이프초년도기본")
    private Long kBYear;

    @Column(name = "KB라이프2차년도기본")
    private Long kB2Year;

    @Column(name = "KB라이프3차년도기본")
    private Long kB3Year;

    @Column(name = "KB라이프장기유지수수료")
    private Long kBMaintenanceCommission;

    @Column(name = "KB라이프고성과GA수수료")
    private Long kBPerformanceGACommission;

    @Column(name = "KB라이프특정상품보너스")
    private Long kBProduct;

    @Column(name = "구_푸르덴셜초년도수수료")
    private Long YearCommission;

    @Column(name = "구_푸르덴셜계약유지")
    private Long ContractMaintenance;

    @Column(name = "구_푸르덴셜2차년도")
    private Long col2Year;

    @Column(name = "구_푸르덴셜3차년도")
    private Long col3Year;

    @Column(name = "구_푸르덴셜4차년도")
    private Long col4Year;

    @Column(name = "구_푸르덴셜기타RC")
    private Long EtcRc;

    @Column(name = "구_푸르덴셜장기수수료")
    private Long commissionAlt;

    @Column(name = "구_푸르덴셜PB")
    private Long PB;

    @Column(name = "구_푸르덴셜PI")
    private Long PI;

    @Column(name = "구_푸르덴셜OA")
    private Long OA;

    @Column(name = "구_푸르덴셜LTPI")
    private Long LTPI;

    @Column(name = "구_푸르덴셜장기유지보너스")
    private Long LongTermMaintenanceBonus;

    @Column(name = "구_푸르덴셜건강특약특별보너스")
    private Long By;

    @Column(name = "구_KB기본수수료")
    private Long KBCommission;

    @Column(name = "구_KB특정상품수수료")
    private Long KBProductCommission;

    @Column(name = "구_KB성과수수료")
    private Long KBPerformanceCommission;

    @Column(name = "구_KBPC_운영")
    private Long KBPC;

    @Column(name = "구_KB보장성우대")
    private Long KB;

    @Column(name = "구_KB기타수수료")
    private Long KBOtherCommission;

    @Column(name = "당월수수료")
    private Long currentMonthCommission;

}