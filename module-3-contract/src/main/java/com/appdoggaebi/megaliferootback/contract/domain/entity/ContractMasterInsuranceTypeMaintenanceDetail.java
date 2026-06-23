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
@Table(name = "계약마스터_보종별유지내역")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractMasterInsuranceTypeMaintenanceDetail.Id.class)
public class ContractMasterInsuranceTypeMaintenanceDetail {

    @jakarta.persistence.Id
    @Column(name = "기준년월", length = 6)
    private String baseMonth;

    @jakarta.persistence.Id
    @Column(name = "당월연체구분", length = 1)
    private String currentMonthOverdueCategory;

    @jakarta.persistence.Id
    @Column(name = "보험료금액구분", length = 1)
    private String premiumAmountCategory;

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "지사코드", length = 10)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 10)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "팀코드", length = 10)
    private String teamCode;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "유지회차")
    private Long maintenanceInstallment;

    @jakarta.persistence.Id
    @Column(name = "보종코드", length = 10)
    private String insuranceTypeCode;

    @Column(name = "본부명", length = 80)
    private String headquartersName;

    @Column(name = "지사명", length = 80)
    private String branchName;

    @Column(name = "지점명", length = 80)
    private String subBranchName;

    @Column(name = "팀명", length = 80)
    private String teamName;

    @Column(name = "사원명", length = 50)
    private String employeeName;

    @Column(name = "성립료전체")
    private Long colUnnamed;

    @Column(name = "유지료전체")
    private Long maintenance;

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
        private String baseMonth;
        private String currentMonthOverdueCategory;
        private String premiumAmountCategory;
        private String headquartersCode;
        private String branchCode;
        private String subBranchCode;
        private String teamCode;
        private String employeeCode;
        private String insuranceCompanyCode;
        private Long maintenanceInstallment;
        private String insuranceTypeCode;
    }
}