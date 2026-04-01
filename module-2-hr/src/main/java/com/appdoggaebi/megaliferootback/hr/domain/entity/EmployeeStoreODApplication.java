package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원점포이동_신청")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeStoreODApplication.Id.class)
public class EmployeeStoreODApplication {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @jakarta.persistence.Id
    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @jakarta.persistence.Id
    @Column(name = "현재조직코드", length = 10)
    private String OrganizationCode;

    @jakarta.persistence.Id
    @Column(name = "이동조직코드", length = 10)
    private String OrganizationCode2;

    @Column(name = "SPIN조직코드", length = 10)
    private String sPINOrganizationCode;

    @Column(name = "조직변경년월", length = 6)
    private String organizationChange;

    @Column(name = "접수사원코드", length = 10)
    private String EmployeeCode;

    @Column(name = "현재지사코드", length = 10)
    private String BranchCode;

    @Column(name = "이동지사코드", length = 10)
    private String BranchCode2;

    @Column(name = "지사장사원코드", length = 10)
    private String branchManagerEmployeeCode;

    @Column(name = "지사장승인여부", length = 1)
    private String branchManagerApprovalYn;

    @Column(name = "지사장승인일자", length = 8)
    private String branchManagerApprovalDate;

    @Column(name = "승인사원코드", length = 10)
    private String EmployeeCode2;

    @Column(name = "승인일자", length = 8)
    private String approvalDate;

    @Column(name = "승인여부", length = 1)
    private String approvalYn;

    @Column(name = "비고", length = 500)
    private String remarks;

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
        private Integer serialNumber;
        private String requestDate;
        private String OrganizationCode;
        private String OrganizationCode2;
    }
}