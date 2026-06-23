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
@Table(name = "계약_유지율_보험사항목별_상세_0819")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractMaintenanceRateInsuranceCompanyItemByDetail0819.Id.class)
public class ContractMaintenanceRateInsuranceCompanyItemByDetail0819 {

    @jakarta.persistence.Id
    @Column(name = "산출년월", length = 6)
    private String colUnnamed;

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
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 200)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 100)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "납입방법코드", length = 10)
    private String paymentMethodCode;

    @jakarta.persistence.Id
    @Column(name = "납입방법", length = 50)
    private String paymentMethod;

    @jakarta.persistence.Id
    @Column(name = "계약상태명", length = 50)
    private String contractStatusName;

    @jakarta.persistence.Id
    @Column(name = "최종납입월도", length = 6)
    private String lastPaymentMonth;

    @jakarta.persistence.Id
    @Column(name = "경과회차")
    private Integer elapsedInstallment;

    @jakarta.persistence.Id
    @Column(name = "최종납입회차")
    private Integer lastPaymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "모집고")
    private Long colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "유지고")
    private Long maintenance;

    @jakarta.persistence.Id
    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @jakarta.persistence.Id
    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String colUnnamed;
        private String insuranceCompanyCode;
        private String insuranceCompanyName;
        private String policyNumber;
        private String employeeCode;
        private String productName;
        private String contractorName;
        private String contractDate;
        private String paymentMethodCode;
        private String paymentMethod;
        private String contractStatusName;
        private String lastPaymentMonth;
        private Integer elapsedInstallment;
        private Integer lastPaymentInstallment;
        private Long colUnnamed2;
        private Long maintenance;
        private String registerEmployeeCode;
        private LocalDateTime registerDate;
        private String modifyEmployeeCode;
        private LocalDateTime modifyDate;
    }
}