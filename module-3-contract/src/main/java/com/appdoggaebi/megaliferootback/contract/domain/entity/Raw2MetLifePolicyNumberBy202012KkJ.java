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
@Table(name = "RAW2_메트라이프_증번별202012까지")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2MetLifePolicyNumberBy202012KkJ.Id.class)
public class Raw2MetLifePolicyNumberBy202012KkJ {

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

    @Column(name = "실효소멸일자", length = 10)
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

    @Column(name = "승환구분코드", length = 10)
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

    @Column(name = "SC금액")
    private Long sCAmount;

    @Column(name = "당월모집SC")
    private Long currentMonthSC;

    @Column(name = "환수SC")
    private Long refundSC;

    @Column(name = "추가납SC")
    private Long SC;

    @Column(name = "부활SC")
    private Long SC2;

    @Column(name = "부활SC가산여부", length = 50)
    private String SCYn;

    @Column(name = "환수예상SC금액")
    private Long refundSCAmount;

    @Column(name = "SC1차년도")
    private Long sC1Year;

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

    @Column(name = "SC2차년도")
    private Long sC2Year;

    @Column(name = "유지BC2차년도")
    private Long maintenanceBC2Year;

    @Column(name = "부활BC2차년도")
    private Long BC2Year;

    @Column(name = "환수BC2차년도")
    private Long refundBC2Year;

    @Column(name = "대체환수BC2차년도")
    private Long refundBC2YearAlt;

    @Column(name = "대체취소BC2차년도")
    private Long BC2Year2;

    @Column(name = "SC3차년도")
    private Long sC3Year;

    @Column(name = "유지BC3차년도")
    private Long maintenanceBC3Year;

    @Column(name = "환수BC3차년도")
    private Long refundBC3Year;

    @Column(name = "대체환수BC3차년도")
    private Long refundBC3YearAlt;

    @Column(name = "대체취소BC3차년도")
    private Long BC3Year;

    @Column(name = "잔여BC")
    private Long BC;

    @Column(name = "PB환수율", precision = 8, scale = 2)
    private BigDecimal pBRefundRate;

    @Column(name = "PB환수금액")
    private Long pBRefundAmount;

    @Column(name = "PB부활금액")
    private Long pBAmount;

    @Column(name = "CB환수율", precision = 8, scale = 2)
    private BigDecimal cBRefundRate;

    @Column(name = "CB환수금액")
    private Long cBRefundAmount;

    @Column(name = "CB부활금액")
    private Long cBAmount;

    @Column(name = "전략보너스환수금액")
    private Long RefundAmount;

    @Column(name = "전략보너스부활금액")
    private Long Amount;

    @Column(name = "장기유지보너스지급")
    private Long longTermMaintenanceBonusPayment;

    @Column(name = "장기유지보너스환수")
    private Long longTermMaintenanceBonusRefund;

    @Column(name = "PMB지급")
    private Long pMBPayment;

    @Column(name = "PMB환수")
    private Long pMBRefund;

    @Column(name = "PI지급")
    private Long pIPayment;

    @Column(name = "PI환수")
    private Long pIRefund;

    @Column(name = "업적보너스환수")
    private Long Refund;

    @Column(name = "우대보너스환수")
    private Long Refund2;

    @Column(name = "specialPB환수")
    private Long specialPBRefund;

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