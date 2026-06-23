package com.appdoggaebi.megaliferootback.contract.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Entity
@Table(name = "증번관리2")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class CollectionNumberManagement2 {

    @Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "보험사명", length = 50)
    private String insuranceCompanyName;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "사용인코드", length = 50)
    private String agentCode;

    @Column(name = "사업단코드", length = 20)
    private String businessUnitCode2;

    @Column(name = "지사코드", length = 20)
    private String branchCode;

    @Column(name = "지점코드", length = 20)
    private String subBranchCode;

    @Column(name = "사업단명", length = 50)
    private String businessUnitName;

    @Column(name = "지사명", length = 50)
    private String branchName;

    @Column(name = "지점명", length = 50)
    private String subBranchName;

    @Column(name = "사원코드", length = 20)
    private String employeeCode;

    @Column(name = "사원명", length = 50)
    private String employeeName;

    @Column(name = "비고", length = 100)
    private String remarks;

}