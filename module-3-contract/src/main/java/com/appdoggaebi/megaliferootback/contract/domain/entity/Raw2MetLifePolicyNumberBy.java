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
@Table(name = "RAW2_메트라이프_증번별")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2MetLifePolicyNumberBy.Id.class)
public class Raw2MetLifePolicyNumberBy {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "모집자코드", length = 50)
    private String recruiterCode;

    @Column(name = "수금자코드", length = 50)
    private String collectorCode;

    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @Column(name = "계약상세상태", length = 50)
    private String contractDetailStatus;

    @Column(name = "주보종명", length = 50)
    private String InsuranceTypeName;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "납입주기명", length = 50)
    private String paymentCycleName;

    @Column(name = "당월입금회차")
    private Long currentMonthInstallment;

    @Column(name = "납입보험료")
    private Long paidPremium;

    @Column(name = "SC금액")
    private Long sCAmount;

    @Column(name = "최종납입년월", length = 10)
    private String colUnnamed;

    @Column(name = "모집BC1차년도")
    private Long BC1Year;

    @Column(name = "유지BC1차년도")
    private Long maintenanceBC1Year;

    @Column(name = "부활BC1차년도")
    private Long BC1Year2;

    @Column(name = "환수BC1차년도")
    private Long refundBC1Year;

    @Column(name = "승환환수BC1차년도")
    private Long refundBC1YearAlt;

    @Column(name = "승환취소BC1차년도")
    private Long BC1Year3;

    @Column(name = "유지BC2차년도")
    private Long maintenanceBC2Year;

    @Column(name = "부활BC2차년도")
    private Long BC2Year;

    @Column(name = "환수BC2차년도")
    private Long refundBC2Year;

    @Column(name = "유지BC3차년도")
    private Long maintenanceBC3Year;

    @Column(name = "환수BC3차년도")
    private Long refundBC3Year;

    @Column(name = "당월모집SC")
    private Long currentMonthSC;

    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @Column(name = "환수SC")
    private Long refundSC;

    @Column(name = "전월입금회차")
    private Long previousMonthInstallment;

    @Column(name = "부활SC")
    private Long SC;

    @Column(name = "유지FYC")
    private Long maintenanceFYC;

    @Column(name = "부활FYC")
    private Long FYC;

    @Column(name = "환수FYC")
    private Long refundFYC;

    @Column(name = "GA유지OV")
    private Long gAMaintenanceOV;

    @Column(name = "GA부활OV")
    private Long gAOV;

    @Column(name = "GA환수OV")
    private Long gARefundOV;

    @Column(name = "장기유지보너스지급")
    private Long longTermMaintenanceBonusPayment;

    @Column(name = "장기유지보너스환수")
    private Long longTermMaintenanceBonusRefund;

    @Column(name = "업적보너스지급")
    private Long Payment;

    @Column(name = "업적보너스환수")
    private Long Refund;

    @Column(name = "우대보너스지급")
    private Long Payment2;

    @Column(name = "우대보너스환수")
    private Long Refund2;

    @Column(name = "SpecialPB지급")
    private Long specialPBPayment;

    @Column(name = "SpecialPB환수")
    private Long specialPBRefund;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
    }
}