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
@Table(name = "RAW2_동양생명_계약관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2DongyangLifeContractManagement.Id.class)
public class Raw2DongyangLifeContractManagement {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집사번", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "수금사번", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "지점", length = 50)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 200)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "장단", length = 50)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "최종회차", length = 50)
    private String Installment;

    @jakarta.persistence.Id
    @Column(name = "계약월", length = 50)
    private String contract;

    @jakarta.persistence.Id
    @Column(name = "납방", length = 50)
    private String colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "월납기준", length = 50)
    private String Standard;

    @jakarta.persistence.Id
    @Column(name = "환산")
    private Long conversion;

    @jakarta.persistence.Id
    @Column(name = "최종월", length = 50)
    private String colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "계약자", length = 50)
    private String contractor;

    @jakarta.persistence.Id
    @Column(name = "해촉일", length = 50)
    private String colUnnamed6;

    @jakarta.persistence.Id
    @Column(name = "계약관리")
    private Long contractManagement;

    @jakarta.persistence.Id
    @Column(name = "해촉사유", length = 50)
    private String colUnnamed7;

    @jakarta.persistence.Id
    @Column(name = "장기유지보너스")
    private Long longTermMaintenanceBonus;

    @jakarta.persistence.Id
    @Column(name = "차년도환산")
    private Long YearConversion;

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
        private String policyNumber;
        private String colUnnamed;
        private String colUnnamed2;
        private String subBranchCode;
        private String productName;
        private String colUnnamed3;
        private String Installment;
        private String contract;
        private String colUnnamed4;
        private String Standard;
        private Long conversion;
        private String colUnnamed5;
        private String contractor;
        private String colUnnamed6;
        private Long contractManagement;
        private String colUnnamed7;
        private Long longTermMaintenanceBonus;
        private Long YearConversion;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}