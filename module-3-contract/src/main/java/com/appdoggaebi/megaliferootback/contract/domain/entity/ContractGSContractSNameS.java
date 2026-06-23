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
@Table(name = "계약_관심계약소명서")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractGSContractSNameS.Id.class)
public class ContractGSContractSNameS {

    @jakarta.persistence.Id
    @Column(name = "소명등록일자", length = 8)
    private String NameRegisterDate;

    @jakarta.persistence.Id
    @Column(name = "소명등록점포코드", length = 10)
    private String NameRegistrationStoreCode;

    @jakarta.persistence.Id
    @Column(name = "소명등록사원코드", length = 10)
    private String NameRegisterEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "소명등록사원명", length = 30)
    private String NameRegistrationEmployeeName;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @Column(name = "피보험자명", length = 50)
    private String insuredName;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "납기", length = 10)
    private String colUnnamed;

    @Column(name = "모집사원코드", length = 10)
    private String recruitEmployeeCode;

    @Column(name = "모집사원명", length = 30)
    private String recruitEmployeeName;

    @Column(name = "계약체결과정", length = 4000)
    private String contractResult;

    @Column(name = "계약유지능력", length = 4000)
    private String contractMaintenance;

    @Column(name = "모집자관련사항", length = 4000)
    private String recruiterRelatedMatter;

    @Column(name = "지사장승인사원코드", length = 10)
    private String branchManagerEmployeeCode;

    @Column(name = "지사장승인사원명", length = 30)
    private String branchManagerEmployeeName;

    @Column(name = "지사장승인일자", length = 8)
    private String branchManagerApprovalDate;

    @Column(name = "지사장승인상태", length = 10)
    private String branchManagerStatus;

    @Column(name = "본부장승인사원코드", length = 10)
    private String headquartersCodeEmployeeCode;

    @Column(name = "본부장승인사원명", length = 30)
    private String headquartersCodeEmployeeName;

    @Column(name = "본부장승인일자", length = 8)
    private String headquartersCodeApprovalDate;

    @Column(name = "본부장승인상태", length = 10)
    private String headquartersCodeStatus;

    @Column(name = "논리삭제여부", length = 1)
    private String logicalDeleteYn;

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
        private String NameRegisterDate;
        private String NameRegistrationStoreCode;
        private String NameRegisterEmployeeCode;
        private Long serialNumber;
    }
}