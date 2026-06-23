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
@Table(name = "RAW2_삼성생명_유지계약리스트")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2SamsungLifeMaintenanceContractRST.Id.class)
public class Raw2SamsungLifeMaintenanceContractRST {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "수금설계사", length = 20)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "모집설계사", length = 20)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "계약번호", length = 50)
    private String contractNumber;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "납입회수")
    private Long colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 10)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "청약일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "월납월초")
    private Long colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "환산월초")
    private Long conversion;

    @jakarta.persistence.Id
    @Column(name = "효율월초")
    private Long Rate;

    @jakarta.persistence.Id
    @Column(name = "신계약유지수당")
    private Long ContractMaintenance;

    @jakarta.persistence.Id
    @Column(name = "TP")
    private Long tp;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 50)
    private String insuranceType;

    @jakarta.persistence.Id
    @Column(name = "계약관리커미션")
    private Long contractManagement;

    @jakarta.persistence.Id
    @Column(name = "전략커미션")
    private Long colUnnamed5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String colUnnamed;
        private String colUnnamed2;
        private String contractNumber;
        private String contractorName;
        private Long colUnnamed3;
        private String paymentCycle;
        private String DateValue;
        private String productName;
        private Long colUnnamed4;
        private Long conversion;
        private Long Rate;
        private Long ContractMaintenance;
        private Long tp;
        private Long totalPremium;
        private String insuranceType;
        private Long contractManagement;
        private Long colUnnamed5;
    }
}