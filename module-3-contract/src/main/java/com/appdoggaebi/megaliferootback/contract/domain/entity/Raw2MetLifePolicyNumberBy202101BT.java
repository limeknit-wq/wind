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
@Table(name = "RAW2_메트라이프_증번별202101부터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2MetLifePolicyNumberBy202101BT.Id.class)
public class Raw2MetLifePolicyNumberBy202101BT {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "영업소코드", length = 50)
    private String Code;

    @Column(name = "대리점명", length = 50)
    private String Name;

    @Column(name = "지사코드", length = 50)
    private String branchCode;

    @Column(name = "지사명", length = 50)
    private String branchName;

    @Column(name = "모집자코드", length = 50)
    private String recruiterCode;

    @Column(name = "모집인명", length = 50)
    private String Name2;

    @Column(name = "수금자코드", length = 50)
    private String collectorCode;

    @Column(name = "수금자명", length = 50)
    private String collectorName;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "실효소멸일자", length = 8)
    private String ExpiryDate;

    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @Column(name = "계약상태코드", length = 10)
    private String contractStatusCode;

    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @Column(name = "주보종코드", length = 10)
    private String InsuranceTypeCode;

    @Column(name = "주보종명", length = 100)
    private String InsuranceTypeName;

    @Column(name = "계약상세상태코드", length = 10)
    private String contractDetailStatusCode;

    @Column(name = "계약상세상태", length = 50)
    private String contractDetailStatus;

    @Column(name = "대체구분코드", length = 10)
    private String CategoryCode;

    @Column(name = "납입주기코드", length = 10)
    private String paymentCycleCode;

    @Column(name = "납입주기명", length = 50)
    private String paymentCycleName;

    @Column(name = "납입기간", length = 10)
    private String colUnnamed;

    @Column(name = "납입보험료KRW")
    private Long paidPremiumKRW;

    @Column(name = "납입보험료USD", precision = 18, scale = 3)
    private BigDecimal paidPremiumUSD;

    @Column(name = "신계약마감년월", length = 6)
    private String ContractClosingMonth;

    @Column(name = "당월입금회차")
    private Long currentMonthInstallment;

    @Column(name = "전월입금회차")
    private Long previousMonthInstallment;

    @Column(name = "당월납입횟수")
    private Long currentMonth;

    @Column(name = "최종납입일자", length = 10)
    private String lastPayDate;

    @Column(name = "최종납입년월", length = 6)
    private String colUnnamed2;

    @Column(name = "CSC금액")
    private Long cSCAmount;

    @Column(name = "CSC1차년도")
    private Long cSC1Year;

    @Column(name = "모집BC1차년도")
    private Long BC1Year;

    @Column(name = "유지BC1차년도")
    private Long maintenanceBC1Year;

    @Column(name = "부활BC1차년도")
    private Long BC1Year2;

    @Column(name = "환수BC1차년도")
    private Long refundBC1Year;

    @Column(name = "대체환수BC1차년도")
    private Long refundBC1YearAlt;

    @Column(name = "대체취소BC1차년도")
    private Long BC1Year3;

    @Column(name = "CSC2차년도")
    private Long cSC2Year;

    @Column(name = "유지BC2차년도")
    private Long maintenanceBC2Year;

    @Column(name = "부활BC2차년도")
    private Long BC2Year;

    @Column(name = "환수BC2차년도")
    private Long refundBC2Year;

    @Column(name = "CSC3차년도")
    private Long cSC3Year;

    @Column(name = "유지BC3차년도")
    private Long maintenanceBC3Year;

    @Column(name = "환수BC3차년도")
    private Long refundBC3Year;

    @Column(name = "유지BC4차년도")
    private Long maintenanceBC4Year;

    @Column(name = "환수BC4차년도")
    private Long refundBC4Year;

    @Column(name = "잔여BC")
    private Long BC;

    @Column(name = "환수CSC1차년도")
    private Long refundCSC1Year;

    @Column(name = "부활CSC1차년도")
    private Long cSC1YearAlt;

    @Column(name = "환수CSC2차년도")
    private Long refundCSC2Year;

    @Column(name = "부활CSC2차년도")
    private Long cSC2YearAlt;

    @Column(name = "환수CSC3차년도")
    private Long refundCSC3Year;

    @Column(name = "DI지급금액")
    private Long dIPaymentAmount2;

    @Column(name = "DI환수금액")
    private Long dIRefundAmount;

    @Column(name = "GC지급률", precision = 10, scale = 4)
    private BigDecimal gCPayment;

    @Column(name = "지급GC1차년도")
    private Long paymentGC1Year;

    @Column(name = "부활GC1차년도")
    private Long GC1Year;

    @Column(name = "환수GC1차년도")
    private Long refundGC1Year;

    @Column(name = "대체환수GC1차년도")
    private Long refundGC1YearAlt;

    @Column(name = "대체취소GC1차년도")
    private Long GC1Year2;

    @Column(name = "지급GC2차년도")
    private Long paymentGC2Year;

    @Column(name = "환수GC2차년도")
    private Long refundGC2Year;

    @Column(name = "GC보종", length = 100)
    private String gCInsuranceType;

    @Column(name = "성적")
    private Long colUnnamed3;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
    }
}