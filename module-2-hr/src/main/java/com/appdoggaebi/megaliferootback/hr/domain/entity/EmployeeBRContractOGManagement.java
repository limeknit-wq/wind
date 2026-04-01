package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_블루계약_이관관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeBRContractOGManagement.Id.class)
public class EmployeeBRContractOGManagement {

    @jakarta.persistence.Id
    @Column(name = "이관일련번호")
    private Integer SerialNumber;

    @jakarta.persistence.Id
    @Column(name = "해촉사원코드", length = 10)
    private String EmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "해촉예정일", length = 8)
    private String colUnnamed;

    @Column(name = "이관요청_CM사원코드", length = 10)
    private String CMEmployeeCode;

    @Column(name = "이관요청_일자", length = 8)
    private String DateValue;

    @Column(name = "이관요청_MP승인여부", length = 1)
    private String MPApprovalYn;

    @Column(name = "이관요청_MP승인사원코드", length = 10)
    private String MPEmployeeCode;

    @Column(name = "이관요청_MP승인일자", length = 8)
    private String MPApprovalDate;

    @Column(name = "이관요청_EP승인여부", length = 1)
    private String EPApprovalYn;

    @Column(name = "이관요청_EP승인사원코드", length = 10)
    private String EPEmployeeCode;

    @Column(name = "이관요청_EP승인일자", length = 8)
    private String EPApprovalDate;

    @Column(name = "이관요청_본사승인여부", length = 1)
    private String ApprovalYn;

    @Column(name = "이관요청_본사승인사원코드", length = 10)
    private String HeadOfficeApprovalEmployeeCode;

    @Column(name = "이관요청_본사승인일자", length = 8)
    private String ApprovalDate;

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
        private String colUnnamed;
    }
}