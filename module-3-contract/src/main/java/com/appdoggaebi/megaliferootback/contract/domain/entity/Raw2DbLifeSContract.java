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
@Table(name = "RAW2_DB생명_신계약")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2DbLifeSContract.Id.class)
public class Raw2DbLifeSContract {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "모집코드", length = 20)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "수금코드", length = 20)
    private String Code2;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 20)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "납입기간", length = 20)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Integer installment;

    @jakarta.persistence.Id
    @Column(name = "일시납수수료")
    private Long Commission;

    @jakarta.persistence.Id
    @Column(name = "보험종류", length = 50)
    private String insuranceKind;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "신계약환산")
    private Long ContractConversion;

    @jakarta.persistence.Id
    @Column(name = "영업부", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "지사", length = 50)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "계약자성명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "환산1차")
    private Long conversion1;

    @jakarta.persistence.Id
    @Column(name = "환산2차")
    private Long conversion2;

    @jakarta.persistence.Id
    @Column(name = "환산3차")
    private Long conversion3;

    @jakarta.persistence.Id
    @Column(name = "환산4차")
    private Long conversion4;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 50)
    private String insuranceType;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "신계약관리")
    private Long ContractManagement;

    @jakarta.persistence.Id
    @Column(name = "판매촉진")
    private Long sales;

    @jakarta.persistence.Id
    @Column(name = "성과보너스")
    private Long performanceBonus;

    @jakarta.persistence.Id
    @Column(name = "장기유지")
    private Long Maintenance;

    @jakarta.persistence.Id
    @Column(name = "계약월", length = 10)
    private String contract;

    @jakarta.persistence.Id
    @Column(name = "상품보종", length = 20)
    private String productInsuranceType;

    @jakarta.persistence.Id
    @Column(name = "수금수수료")
    private Long collectionCommission;

    @jakarta.persistence.Id
    @Column(name = "임시1", length = 50)
    private String temp1;

    @jakarta.persistence.Id
    @Column(name = "임시2", length = 50)
    private String temp2;

    @jakarta.persistence.Id
    @Column(name = "임시3", length = 50)
    private String temp3;

    @jakarta.persistence.Id
    @Column(name = "임시4", length = 50)
    private String temp4;

    @jakarta.persistence.Id
    @Column(name = "임시5", length = 50)
    private String temp5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String Code;
        private String Code2;
        private String policyNumber;
        private String paymentCycle;
        private String colUnnamed;
        private Integer installment;
        private Long Commission;
        private String insuranceKind;
        private Long totalPremium;
        private Long ContractConversion;
        private String colUnnamed2;
        private String branchCode;
        private String contractorName;
        private Long conversion1;
        private Long conversion2;
        private Long conversion3;
        private Long conversion4;
        private String insuranceType;
        private String contractDate;
        private Long ContractManagement;
        private Long sales;
        private Long performanceBonus;
        private Long Maintenance;
        private String contract;
        private String productInsuranceType;
        private Long collectionCommission;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}