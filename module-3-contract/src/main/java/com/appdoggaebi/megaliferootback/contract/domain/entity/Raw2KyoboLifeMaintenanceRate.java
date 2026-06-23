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
@Table(name = "RAW2_교보생명_유지율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2KyoboLifeMaintenanceRate.Id.class)
public class Raw2KyoboLifeMaintenanceRate {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 50)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "지점명", length = 100)
    private String subBranchName;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 50)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "사원명", length = 50)
    private String employeeName;

    @jakarta.persistence.Id
    @Column(name = "25회차통산유지_성립")
    private Long col25InstallmentMaintenance;

    @jakarta.persistence.Id
    @Column(name = "25회차통산유지_유지")
    private Long col25InstallmentMaintenance_Maintenance;

    @jakarta.persistence.Id
    @Column(name = "사업단", length = 50)
    private String businessUnitCode;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "보험료")
    private Long premium;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String subBranchCode;
        private String subBranchName;
        private String policyNumber;
        private String contractStatus;
        private String employeeCode;
        private String employeeName;
        private Long col25InstallmentMaintenance;
        private Long col25InstallmentMaintenance_Maintenance;
        private String businessUnitCode;
        private String contractDate;
        private Long premium;
    }
}