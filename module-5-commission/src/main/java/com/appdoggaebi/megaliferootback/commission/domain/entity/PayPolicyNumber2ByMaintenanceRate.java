package com.appdoggaebi.megaliferootback.commission.domain.entity;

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
@Table(name = "Pay_증권번호별유지율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayPolicyNumber2ByMaintenanceRate.Id.class)
public class PayPolicyNumber2ByMaintenanceRate {

    @jakarta.persistence.Id
    @Column(name = "마감일자", length = 8)
    private String closingDateValue;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 50)
    private String insuranceCompanyCode;

    @Column(name = "원장지점코드", length = 50)
    private String subBranchCodeAlt;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "사용인코드", length = 20)
    private String agentCode;

    @Column(name = "사용인명", length = 50)
    private String agentName;

    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @Column(name = "원장지점명", length = 100)
    private String SubBranchName;

    @Column(name = "원장사업단", length = 50)
    private String BusinessUnitCode;

    @Column(name = "모집고")
    private Long colUnnamed;

    @Column(name = "유지고")
    private Long maintenance;

    @Column(name = "사원코드", length = 20)
    private String employeeCode;

    @Column(name = "본부코드", length = 50)
    private String headquartersCode;

    @Column(name = "지사코드", length = 50)
    private String branchCode;

    @Column(name = "지점코드", length = 50)
    private String subBranchCode;

    @Column(name = "팀코드", length = 50)
    private String teamCode;

    @Column(name = "단위구분", length = 1)
    private String Category;

    @Column(name = "비고", length = 250)
    private String remarks;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closingDateValue;
        private String insuranceCompanyCode;
    }
}