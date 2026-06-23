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
@Table(name = "계약_계약상태업로드")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractContractStatusUpload.Id.class)
public class ContractContractStatusUpload {

    @jakarta.persistence.Id
    @Column(name = "작업일자", length = 8)
    private String workDate;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 15)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @Column(name = "계약상태변경일자", length = 10)
    private String contractStatusChangeDateValue;

    @Column(name = "계약자명", length = 30)
    private String contractorName;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "상품코드", length = 20)
    private String productCode;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "최종납입월도", length = 8)
    private String lastPaymentMonth;

    @Column(name = "관리사원코드", length = 50)
    private String managerEmployeeCode;

    @Column(name = "관리사용인코드", length = 50)
    private String managementAgentCode;

    @Column(name = "관리사원명", length = 50)
    private String managementEmployeeName;

    @Column(name = "모집사원코드", length = 50)
    private String recruitEmployeeCode;

    @Column(name = "모집사용인코드", length = 50)
    private String recruitAgentCode;

    @Column(name = "모집사원명", length = 50)
    private String recruitEmployeeName;

    @Column(name = "수금사원코드", length = 50)
    private String collectionEmployeeCode;

    @Column(name = "수금사용인코드", length = 50)
    private String collectionAgentCode;

    @Column(name = "수금사원명", length = 50)
    private String collectionEmployeeName;

    @Column(name = "계약반영여부", length = 2)
    private String contractYn;

    @Column(name = "계약미반영사유", length = 200)
    private String contract;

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
        private String workDate;
        private String insuranceCompanyCode;
        private String policyNumber;
        private String contractStatus;
    }
}