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
@Table(name = "RAW2_DGB생명_신계약")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2DgbLifeSContract.Id.class)
public class Raw2DgbLifeSContract {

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
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "최초환산성적")
    private Long Conversion;

    @jakarta.persistence.Id
    @Column(name = "납방")
    private Long colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "납방명", length = 50)
    private String Name;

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
    private String colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "사유구분명", length = 50)
    private String CategoryName;

    @jakarta.persistence.Id
    @Column(name = "보종2", length = 50)
    private String insuranceType2;

    @jakarta.persistence.Id
    @Column(name = "수수료")
    private Long commission;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String colUnnamed;
        private String colUnnamed2;
        private String contractorName;
        private Long totalPremium;
        private Long Conversion;
        private Long colUnnamed3;
        private String Name;
        private String insuranceType;
        private String productName;
        private String contractDate;
        private String colUnnamed4;
        private String CategoryName;
        private String insuranceType2;
        private Long commission;
    }
}