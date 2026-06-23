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
@Table(name = "RAW2_증번관리2")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2PolicyNumberManagement2.Id.class)
public class Raw2PolicyNumberManagement2 {

    @jakarta.persistence.Id
    @Column(name = "마감일자", length = 10)
    private String closingDateValue;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "보험사명", length = 50)
    private String insuranceCompanyName;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "사용인코드", length = 50)
    private String agentCode;

    @jakarta.persistence.Id
    @Column(name = "사업단코드", length = 20)
    private String businessUnitCode2;

    @jakarta.persistence.Id
    @Column(name = "지사코드", length = 20)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 20)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "사업단명", length = 50)
    private String businessUnitName;

    @jakarta.persistence.Id
    @Column(name = "지사명", length = 50)
    private String branchName;

    @jakarta.persistence.Id
    @Column(name = "지점명", length = 50)
    private String subBranchName;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 20)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "사원명", length = 50)
    private String employeeName;

    @jakarta.persistence.Id
    @Column(name = "비고", length = 100)
    private String remarks;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closingDateValue;
        private String insuranceCompanyCode;
        private String insuranceCompanyName;
        private String policyNumber;
        private String agentCode;
        private String businessUnitCode2;
        private String branchCode;
        private String subBranchCode;
        private String businessUnitName;
        private String branchName;
        private String subBranchName;
        private String employeeCode;
        private String employeeName;
        private String remarks;
    }
}