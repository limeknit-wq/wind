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
@Table(name = "RAW2_메트라이프_유지율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class Raw2MetLifeMaintenanceRate {

    @Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @Column(name = "모집자", length = 50)
    private String recruiter;

    @Column(name = "모집자코드", length = 50)
    private String recruiterCode;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @Column(name = "모집SC")
    private Long SC;

    @Column(name = "유지SC")
    private Long maintenanceSC;

    @Column(name = "사업단", length = 50)
    private String businessUnitCode;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "보험료")
    private Long premium;

}