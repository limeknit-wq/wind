package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_산재보험관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeSJInsuranceManagement.Id.class)
public class EmployeeSJInsuranceManagement {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "산재구분", length = 2)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "신청구분", length = 2)
    private String applicationCategory;

    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @Column(name = "진행상태", length = 2)
    private String progressStatus;

    @Column(name = "입직_이직일자", length = 8)
    private String DateValue;

    @Column(name = "보류신청사유", length = 100)
    private String Application;

    @Column(name = "이직사유", length = 2)
    private String colUnnamed;

    @Column(name = "기타사유", length = 100)
    private String etc;

    @Column(name = "직종코드", length = 2)
    private String Code;

    @Column(name = "미신청사유", length = 100)
    private String Application2;

    @Column(name = "사업단승인사원코드", length = 10)
    private String businessUnitApprovalEmployeeCode;

    @Column(name = "사업단처리일자", length = 8)
    private String businessUnitProcessDate;

    @Column(name = "적용제외", length = 1)
    private String colUnnamed2;

    @Column(name = "팩스발송일자", length = 8)
    private String DateValue2;

    @Column(name = "본사승인사원코드", length = 10)
    private String headOfficeApprovalEmployeeCode;

    @Column(name = "본사처리일자", length = 8)
    private String headOfficeProcessDate;

    @Column(name = "처리대상월", length = 6)
    private String processing;

    @Column(name = "보류사유", length = 100)
    private String holdReason;

    @Column(name = "비고", length = 200)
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
        private String employeeCode;
        private String Category;
        private String applicationCategory;
    }
}