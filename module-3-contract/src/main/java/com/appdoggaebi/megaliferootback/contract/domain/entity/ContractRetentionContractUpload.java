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
@Table(name = "계약_보유계약업로드")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractRetentionContractUpload.Id.class)
public class ContractRetentionContractUpload {

    @jakarta.persistence.Id
    @Column(name = "작업일자", length = 8)
    private String workDate;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 50)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "원수사계약상태", length = 50)
    private String insurerContractStatus;

    @Column(name = "소멸일자", length = 8)
    private String expiryDate;

    @Column(name = "유지회차")
    private Long maintenanceInstallment;

    @Column(name = "익월환수금액")
    private Long RefundAmount;

    @Column(name = "당월환수금액")
    private Long currentMonthRefundAmount;

    @Column(name = "부활금액")
    private Long Amount;

    @Column(name = "계약일자", length = 50)
    private String contractDate;

    @Column(name = "모집인사용인코드", length = 50)
    private String AgentCode;

    @Column(name = "모집인사원코드", length = 50)
    private String EmployeeCode;

    @Column(name = "수금인사용인코드", length = 50)
    private String AgentCode2;

    @Column(name = "수금인사원코드", length = 50)
    private String EmployeeCode2;

    @Column(name = "계약자명", length = 80)
    private String contractorName;

    @Column(name = "주피보험자", length = 80)
    private String Insured;

    @Column(name = "보종코드", length = 10)
    private String insuranceTypeCode;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "납입방법", length = 10)
    private String paymentMethod;

    @Column(name = "보험가입금액")
    private Long insuranceAmount;

    @Column(name = "최종납입월도", length = 8)
    private String lastPaymentMonth;

    @Column(name = "최종납입회차")
    private Long lastPaymentInstallment;

    @Column(name = "모바일계약여부", length = 1)
    private String mobileContractYn;

    @Column(name = "계약반영여부", length = 2)
    private String contractYn;

    @Column(name = "계약미반영사유", length = 500)
    private String contract;

    @Column(name = "등록사원코드", length = 50)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 50)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String workDate;
        private String insuranceCompanyCode;
        private String policyNumber;
        private Long serialNumber;
    }
}