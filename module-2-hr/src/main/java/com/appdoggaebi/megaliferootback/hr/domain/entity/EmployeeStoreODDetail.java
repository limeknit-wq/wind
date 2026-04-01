package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원점포이동_상세")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeStoreODDetail.Id.class)
public class EmployeeStoreODDetail {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @jakarta.persistence.Id
    @Column(name = "신청일련번호")
    private Integer applicationSerialNumber;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "조직변경년월", length = 6)
    private String organizationChange;

    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @Column(name = "현재조직코드", length = 10)
    private String OrganizationCode;

    @Column(name = "이동조직코드", length = 10)
    private String OrganizationCode2;

    @Column(name = "SPIN조직코드", length = 10)
    private String sPINOrganizationCode;

    @Column(name = "현재지사코드", length = 10)
    private String BranchCode;

    @Column(name = "이동지사코드", length = 10)
    private String BranchCode2;

    @Column(name = "승인사원코드", length = 10)
    private String approvalEmployeeCode;

    @Column(name = "승인일자", length = 8)
    private String approvalDate;

    @Column(name = "승인여부", length = 1)
    private String approvalYn;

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
        private Integer applicationSerialNumber;
        private String employeeCode;
    }
}