package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원보증보험이력")
@IdClass(EmployeeGuaranteeInsurance.Id.class)
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeGuaranteeInsurance {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 9)
    private String employeeCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "사원코드", insertable = false, updatable = false)
    private Employee employee;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 30)
    private String policyNumber;

    @Column(name = "보증보험구분", length = 30)
    private String guaranteeInsuranceType;

    @Column(name = "가입금액")
    private Integer insuranceAmount;

    @Column(name = "적용율")
    private Double applicationRate;

    @Column(name = "시작일자", length = 10)
    private String startDate;

    @Column(name = "종료일자", length = 10)
    private String endDate;

    @Column(name = "갱신일자", length = 10)
    private String renewalDate;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "등록자")
    private Employee registrar;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String employeeCode;
        private String policyNumber;
    }
}
