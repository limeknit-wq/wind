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
@Table(name = "RAW2_DGB생명_비례")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2DgbLifeBR.Id.class)
public class Raw2DgbLifeBR {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집설계사", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "수금설계사", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "최초환산성적")
    private Long Conversion;

    @jakarta.persistence.Id
    @Column(name = "유지성적")
    private Long maintenance;

    @jakarta.persistence.Id
    @Column(name = "수수료")
    private Long commission;

    @jakarta.persistence.Id
    @Column(name = "납입주기")
    private Long paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "납입주기명", length = 50)
    private String paymentCycleName;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 50)
    private String insuranceType;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 200)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 50)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "최종납입년월", length = 10)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "수수료명", length = 50)
    private String commissionName;

    @jakarta.persistence.Id
    @Column(name = "피보험자명", length = 50)
    private String insuredName;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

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
        private Long totalPremium;
        private Long Conversion;
        private Long maintenance;
        private Long commission;
        private Long paymentCycle;
        private String paymentCycleName;
        private String insuranceType;
        private String productName;
        private String contractDate;
        private String colUnnamed3;
        private String commissionName;
        private String insuredName;
        private String contractorName;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}