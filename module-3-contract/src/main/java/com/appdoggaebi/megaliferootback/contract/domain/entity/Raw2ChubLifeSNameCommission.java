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
@Table(name = "RAW2_처브라이프생명_수수료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2ChubLifeSNameCommission.Id.class)
public class Raw2ChubLifeSNameCommission {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집인코드", length = 50)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "수금인코드", length = 50)
    private String Code2;

    @jakarta.persistence.Id
    @Column(name = "대리점차월", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "청약일", length = 10)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "성립일", length = 10)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "상태", length = 10)
    private String status;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "보종코드", length = 50)
    private String insuranceTypeCode;

    @jakarta.persistence.Id
    @Column(name = "주계약", length = 100)
    private String Contract;

    @jakarta.persistence.Id
    @Column(name = "보험료")
    private Long premium;

    @jakarta.persistence.Id
    @Column(name = "증권별총보험료")
    private Long ByPremium;

    @jakarta.persistence.Id
    @Column(name = "성적PC")
    private Long PC;

    @jakarta.persistence.Id
    @Column(name = "LPC")
    private Long lpc;

    @jakarta.persistence.Id
    @Column(name = "RPC")
    private Long rpc;

    @jakarta.persistence.Id
    @Column(name = "NPC")
    private Long npc;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 10)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "주계약납입기간", length = 10)
    private String Contract2;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "승환구분", length = 50)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "승환비율", precision = 18, scale = 5)
    private BigDecimal Rate;

    @jakarta.persistence.Id
    @Column(name = "감액여부", length = 10)
    private String Yn;

    @jakarta.persistence.Id
    @Column(name = "GC지급액")
    private Long gCPaymentAmount;

    @jakarta.persistence.Id
    @Column(name = "PB지급")
    private Long pBPayment;

    @jakarta.persistence.Id
    @Column(name = "특약구분", length = 50)
    private String Category2;

    @jakarta.persistence.Id
    @Column(name = "파트너보너스")
    private Long colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "장기유지보너스")
    private Long longTermMaintenanceBonus;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String Code;
        private String Code2;
        private String colUnnamed;
        private String colUnnamed2;
        private String colUnnamed3;
        private String status;
        private String contractorName;
        private String insuranceTypeCode;
        private String Contract;
        private Long premium;
        private Long ByPremium;
        private Long PC;
        private Long lpc;
        private Long rpc;
        private Long npc;
        private String paymentCycle;
        private String Contract2;
        private Integer paymentInstallment;
        private String Category;
        private BigDecimal Rate;
        private String Yn;
        private Long gCPaymentAmount;
        private Long pBPayment;
        private String Category2;
        private Long colUnnamed4;
        private Long longTermMaintenanceBonus;
    }
}