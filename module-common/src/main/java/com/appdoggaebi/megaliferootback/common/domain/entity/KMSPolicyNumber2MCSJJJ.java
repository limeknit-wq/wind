package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "커미션_증권번호_MC성적조정")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(KMSPolicyNumber2MCSJJJ.Id.class)
public class KMSPolicyNumber2MCSJJJ {

    @jakarta.persistence.Id
    @Column(name = "성명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "설계사코드", length = 10)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "대체판정월", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "계약년월", length = 10)
    private String contract;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "대체계약구분", length = 50)
    private String ContractType;

    @jakarta.persistence.Id
    @Column(name = "MC금액", columnDefinition = "float")
    private Double mCAmount;

    @jakarta.persistence.Id
    @Column(name = "기계약합산SC금액", columnDefinition = "float")
    private Double ContractSCAmount;

    @jakarta.persistence.Id
    @Column(name = "환수MC금액", columnDefinition = "float")
    private Double refundMCAmount;

    @jakarta.persistence.Id
    @Column(name = "대체환수율", columnDefinition = "float")
    private Double RefundRate;

    @jakarta.persistence.Id
    @Column(name = "기지급커미션", columnDefinition = "float")
    private Double Payment;

    @jakarta.persistence.Id
    @Column(name = "환수커미션", columnDefinition = "float")
    private Double refund;

    @jakarta.persistence.Id
    @Column(name = "비고", length = 50)
    private String remarks;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String Name;
        private String Code;
        private String colUnnamed;
        private String insuranceCompanyCode;
        private String policyNumber;
        private String contractorName;
        private String contract;
        private String contractStatus;
        private String ContractType;
        private Double mCAmount;
        private Double ContractSCAmount;
        private Double refundMCAmount;
        private Double RefundRate;
        private Double Payment;
        private Double refund;
        private String remarks;
    }
}