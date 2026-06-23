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
import java.time.LocalDateTime;

@Entity
@Table(name = "계약_보유계약삭제관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractRetentionContractSJManagement.Id.class)
public class ContractRetentionContractSJManagement {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "작업일자", length = 8)
    private String workDate;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "계약존재여부", length = 1)
    private String contractYn;

    @Column(name = "계약삭제여부", length = 1)
    private String contractDeletedYn;

    @Column(name = "매칭계약_납입보험료")
    private Long Contract_PaidPremium;

    @Column(name = "매칭계약_수금사원코드", length = 10)
    private String Contract_CollectionEmployeeCode;

    @Column(name = "매칭계약_모집사원코드", length = 10)
    private String Contract_RecruitEmployeeCode;

    @Column(name = "매칭계약_계약상태", length = 10)
    private String Contract_ContractStatus;

    @Column(name = "매칭계약_상품명", length = 200)
    private String Contract_ProductName;

    @Column(name = "매칭계약_계약일자", length = 10)
    private String Contract_ContractDate;

    @Column(name = "매칭계약_납입회차")
    private Long Contract_PaymentInstallment;

    @Column(name = "매칭계약_최종납입월도", length = 6)
    private String Contract_LastPaymentMonth;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "매칭계약_계약자", length = 200)
    private String Contract_Contractor;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long serialNumber;
        private String workDate;
        private String insuranceCompanyCode;
        private String policyNumber;
    }
}