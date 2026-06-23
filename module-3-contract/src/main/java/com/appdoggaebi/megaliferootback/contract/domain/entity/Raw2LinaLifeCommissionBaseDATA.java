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
@Table(name = "RAW2_라이나생명_수수료기초DATA")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2LinaLifeCommissionBaseDATA.Id.class)
public class Raw2LinaLifeCommissionBaseDATA {

    @jakarta.persistence.Id
    @Column(name = "마감일자", length = 10)
    private String closingDateValue;

    @jakarta.persistence.Id
    @Column(name = "모집자", length = 50)
    private String recruiter;

    @jakarta.persistence.Id
    @Column(name = "수금자", length = 50)
    private String collector;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "납방", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "계약일", length = 10)
    private String contract;

    @jakarta.persistence.Id
    @Column(name = "종납월", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "종납횟수")
    private Long colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "보험료", precision = 18, scale = 3)
    private BigDecimal premium;

    @jakarta.persistence.Id
    @Column(name = "NETAFYC", precision = 18, scale = 3)
    private BigDecimal netafyc;

    @jakarta.persistence.Id
    @Column(name = "모집수수료", precision = 18, scale = 3)
    private BigDecimal Commission;

    @jakarta.persistence.Id
    @Column(name = "계약서비스", precision = 18, scale = 3)
    private BigDecimal contract2;

    @jakarta.persistence.Id
    @Column(name = "신계약성과", precision = 18, scale = 3)
    private BigDecimal ContractPerformance;

    @jakarta.persistence.Id
    @Column(name = "유지성과", precision = 18, scale = 3)
    private BigDecimal maintenancePerformance;

    @jakarta.persistence.Id
    @Column(name = "사무지원", precision = 18, scale = 3)
    private BigDecimal colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "NETCANP", precision = 18, scale = 3)
    private BigDecimal netcanp;

    @jakarta.persistence.Id
    @Column(name = "환수모집수수료", precision = 18, scale = 3)
    private BigDecimal refundCommission;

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
        private String closingDateValue;
        private String recruiter;
        private String collector;
        private String contractStatus;
        private String policyNumber;
        private String colUnnamed;
        private String contract;
        private String colUnnamed2;
        private Long colUnnamed3;
        private String productName;
        private String contractorName;
        private BigDecimal premium;
        private BigDecimal netafyc;
        private BigDecimal Commission;
        private BigDecimal contract2;
        private BigDecimal ContractPerformance;
        private BigDecimal maintenancePerformance;
        private BigDecimal colUnnamed4;
        private BigDecimal netcanp;
        private BigDecimal refundCommission;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}