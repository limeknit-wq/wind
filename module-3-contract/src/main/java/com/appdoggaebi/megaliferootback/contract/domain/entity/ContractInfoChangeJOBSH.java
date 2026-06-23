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
@Table(name = "계약정보_변경작업_백성흠")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractInfoChangeJOBSH.Id.class)
public class ContractInfoChangeJOBSH {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 10)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "계약상세상태", length = 10)
    private String contractDetailStatus;

    @jakarta.persistence.Id
    @Column(name = "최종납입월도", length = 6)
    private String lastPaymentMonth;

    @jakarta.persistence.Id
    @Column(name = "최종납입일", length = 8)
    private String lastPaymentDate;

    @jakarta.persistence.Id
    @Column(name = "최종납입회차")
    private Integer lastPaymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "이력_계약상태", length = 10)
    private String history_ContractStatus;

    @jakarta.persistence.Id
    @Column(name = "이력_계약상세상태", length = 10)
    private String history_ContractDetailStatus;

    @jakarta.persistence.Id
    @Column(name = "이력건수")
    private Integer historyCount;

    @jakarta.persistence.Id
    @Column(name = "수금_최종납입월도", length = 6)
    private String collectionLastPaymentMonth;

    @jakarta.persistence.Id
    @Column(name = "수금_최종납입일", length = 8)
    private String collectionLastPaymentDate;

    @jakarta.persistence.Id
    @Column(name = "수금_최종납입회차")
    private Integer collectionLastPaymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "계약이관구분", length = 6)
    private String contractTransferType;

    @jakarta.persistence.Id
    @Column(name = "계약상태반영여부", length = 1)
    private String contractStatusYn;

    @jakarta.persistence.Id
    @Column(name = "수금내역반영여부", length = 1)
    private String Detail2Yn;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String insuranceCompanyCode;
        private String policyNumber;
        private String contractDate;
        private String contractStatus;
        private String contractDetailStatus;
        private String lastPaymentMonth;
        private String lastPaymentDate;
        private Integer lastPaymentInstallment;
        private String history_ContractStatus;
        private String history_ContractDetailStatus;
        private Integer historyCount;
        private String collectionLastPaymentMonth;
        private String collectionLastPaymentDate;
        private Integer collectionLastPaymentInstallment;
        private String contractTransferType;
        private String contractStatusYn;
        private String Detail2Yn;
    }
}