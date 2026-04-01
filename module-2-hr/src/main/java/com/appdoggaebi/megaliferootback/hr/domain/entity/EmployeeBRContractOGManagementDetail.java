package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_블루계약_이관관리_상세")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeBRContractOGManagementDetail.Id.class)
public class EmployeeBRContractOGManagementDetail {

    @jakarta.persistence.Id
    @Column(name = "이관일련번호")
    private Integer SerialNumber;

    @jakarta.persistence.Id
    @Column(name = "해촉사원코드", length = 10)
    private String EmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "이관요청_QFP사원코드", length = 10)
    private String QFPEmployeeCode;

    @Column(name = "이관요청_QFP사용인코드", length = 30)
    private String QFPAgentCode;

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
        private Integer SerialNumber;
        private String EmployeeCode;
        private String insuranceCompanyCode;
        private String policyNumber;
    }
}