package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_연체율상세")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskOChRateDetail.Id.class)
public class RiskOChRateDetail {

    @jakarta.persistence.Id
    @Column(name = "기준년월", length = 6)
    private String baseMonth;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "계약상태", length = 10)
    private String contractStatus;

    @Column(name = "수납상태", length = 10)
    private String collectionStatus;

    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @Column(name = "최종납입월도", length = 6)
    private String lastPaymentMonth;

    @Column(name = "최종납입일자", length = 8)
    private String lastPayDate;

    @Column(name = "경과회차")
    private Integer elapsedInstallment;

    @Column(name = "최종납입회차")
    private Integer lastPaymentInstallment;

    @Column(name = "모집고")
    private Long colUnnamed;

    @Column(name = "유지고")
    private Long maintenance;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String baseMonth;
        private String employeeCode;
        private String insuranceCompanyCode;
        private String policyNumber;
    }
}