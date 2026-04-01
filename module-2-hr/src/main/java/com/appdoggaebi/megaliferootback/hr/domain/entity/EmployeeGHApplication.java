package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_권한신청")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeGHApplication.Id.class)
public class EmployeeGHApplication {

    @jakarta.persistence.Id
    @Column(name = "신청번호")
    private Long applicationNumber;

    @jakarta.persistence.Id
    @Column(name = "신청일자", length = 10)
    private String requestDate;

    @jakarta.persistence.Id
    @Column(name = "대상사원코드", length = 20)
    private String EmployeeCode;

    @Column(name = "요청사원코드", length = 20)
    private String EmployeeCode2;

    @Column(name = "변경전조직권한코드", length = 10)
    private String changeOrganizationAuthorityCode;

    @Column(name = "변경전권한코드", length = 10)
    private String changeAuthorityCode;

    @Column(name = "변경조직권한코드", length = 10)
    private String changeOrganizationAuthorityCode2;

    @Column(name = "변경권한코드", length = 10)
    private String changeAuthorityCode2;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "승인상태", length = 10)
    private String Status;

    @Column(name = "승인일자", length = 10)
    private String approvalDate;

    @Column(name = "승인사원코드", length = 10)
    private String EmployeeCode3;

    @Column(name = "승인비고", length = 200)
    private String approvalRemarks;

    @Column(name = "등록사원코드", length = 20)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 20)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long applicationNumber;
        private String requestDate;
        private String EmployeeCode;
    }
}