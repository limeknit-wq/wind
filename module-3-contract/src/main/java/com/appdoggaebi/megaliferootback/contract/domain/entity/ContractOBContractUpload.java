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
@Table(name = "계약_일반계약업로드")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractOBContractUpload.Id.class)
public class ContractOBContractUpload {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 15)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "업로드구분", length = 50)
    private String uploadCategory;

    @jakarta.persistence.Id
    @Column(name = "영수일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "원보험료")
    private Long originalPremium;

    @Column(name = "접수상태", length = 50)
    private String receiptStatus;

    @Column(name = "관리인사용인코드", length = 50)
    private String managerAgentCode;

    @Column(name = "관리인사원코드", length = 50)
    private String managementEmployeeCode;

    @Column(name = "관리인사원명", length = 50)
    private String managementEmployeeName;

    @Column(name = "모집인사용인코드", length = 50)
    private String AgentCode;

    @Column(name = "모집인사원코드", length = 50)
    private String EmployeeCode;

    @Column(name = "모집인사원명", length = 50)
    private String EmployeeName;

    @Column(name = "수금인사용인코드", length = 50)
    private String AgentCode2;

    @Column(name = "수금인사원코드", length = 50)
    private String EmployeeCode2;

    @Column(name = "수금인사원명", length = 50)
    private String EmployeeName2;

    @Column(name = "상품코드", length = 20)
    private String productCode;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @Column(name = "보종코드", length = 50)
    private String insuranceTypeCode;

    @Column(name = "납입주기", length = 10)
    private String paymentCycle;

    @Column(name = "배서구분", length = 50)
    private String endorsementType;

    @Column(name = "회차")
    private Long installment;

    @Column(name = "보험만기일", length = 10)
    private String insurance;

    @Column(name = "계약반영여부", length = 2)
    private String contractYn;

    @Column(name = "계약미반영사유", length = 200)
    private String contract;

    @Column(name = "갱신여부", length = 2)
    private String renewalYn;

    @Column(name = "작업구분", length = 20)
    private String workType;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String insuranceCompanyCode;
        private String policyNumber;
        private String uploadCategory;
        private String DateValue;
        private Long originalPremium;
    }
}