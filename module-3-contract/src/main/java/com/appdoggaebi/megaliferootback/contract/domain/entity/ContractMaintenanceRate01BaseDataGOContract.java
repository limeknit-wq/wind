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
@Table(name = "계약_유지율_01_기초자료_고액계약")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractMaintenanceRate01BaseDataGOContract.Id.class)
public class ContractMaintenanceRate01BaseDataGOContract {

    @jakarta.persistence.Id
    @Column(name = "산출년월", length = 6)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 30)
    private String policyNumber;

    @Column(name = "모집사원코드", length = 10)
    private String recruitEmployeeCode;

    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @Column(name = "계약상태", length = 10)
    private String contractStatus;

    @Column(name = "원보험료")
    private Long originalPremium;

    @Column(name = "월납P")
    private Long monthlyPremium;

    @Column(name = "도래회차")
    private Integer upcomingInstallment;

    @Column(name = "납입주기", length = 50)
    private String paymentCycle;

    @Column(name = "최종납입월도", length = 6)
    private String lastPaymentMonth;

    @Column(name = "최종납입회차")
    private Integer lastPaymentInstallment;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String colUnnamed;
        private String insuranceCompanyCode;
        private String policyNumber;
    }
}