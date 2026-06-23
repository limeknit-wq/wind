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
@Table(name = "RAW_FP데이터이관_10월")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RawFPDOTOG10O.Id.class)
public class RawFPDOTOG10O {

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "신전산_관리사원", length = 10)
    private String ManagementEmployee;

    @Column(name = "탐스_관리사원", length = 10)
    private String ManagementEmployee2;

    @Column(name = "신전산_관리사원지점코드", length = 10)
    private String ManagementEmployeeSubBranchCode;

    @Column(name = "탐스_관리사원지점코드", length = 10)
    private String ManagementEmployeeSubBranchCode2;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String policyNumber;
        private String insuranceCompanyCode;
    }
}