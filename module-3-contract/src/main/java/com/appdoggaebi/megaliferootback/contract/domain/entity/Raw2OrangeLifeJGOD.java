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
@Table(name = "RAW2_오렌지라이프_장기우대")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2OrangeLifeJGOD.Id.class)
public class Raw2OrangeLifeJGOD {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "대리점코드", length = 50)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "대리점명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "모집지점코드", length = 50)
    private String SubBranchCode;

    @jakarta.persistence.Id
    @Column(name = "모집지점명", length = 50)
    private String SubBranchName;

    @jakarta.persistence.Id
    @Column(name = "수금지점코드", length = 50)
    private String collectionSubBranchCode;

    @jakarta.persistence.Id
    @Column(name = "수금지점명", length = 50)
    private String SubBranchName2;

    @jakarta.persistence.Id
    @Column(name = "수수료구분", length = 50)
    private String commissionType;

    @jakarta.persistence.Id
    @Column(name = "모집FC코드", length = 50)
    private String recruitFCCode;

    @jakarta.persistence.Id
    @Column(name = "모집FC명", length = 100)
    private String recruitFCName;

    @jakarta.persistence.Id
    @Column(name = "FC코드", length = 50)
    private String fCCode;

    @jakarta.persistence.Id
    @Column(name = "FC명", length = 100)
    private String fCName;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "CMIP")
    private Long cmip;

    @jakarta.persistence.Id
    @Column(name = "CANP")
    private Long canp;

    @jakarta.persistence.Id
    @Column(name = "계약자", length = 200)
    private String contractor;

    @jakarta.persistence.Id
    @Column(name = "정산CANP")
    private Long settlementCANP;

    @jakarta.persistence.Id
    @Column(name = "피보험자", length = 200)
    private String insured;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String Code;
        private String Name;
        private String SubBranchCode;
        private String SubBranchName;
        private String collectionSubBranchCode;
        private String SubBranchName2;
        private String commissionType;
        private String recruitFCCode;
        private String recruitFCName;
        private String fCCode;
        private String fCName;
        private String contractDate;
        private Integer paymentInstallment;
        private Long cmip;
        private Long canp;
        private String contractor;
        private Long settlementCANP;
        private String insured;
    }
}