package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_직책변경관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeJChChangeManagement.Id.class)
public class EmployeeJChChangeManagement {

    @jakarta.persistence.Id
    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "신청자사번", length = 10)
    private String application;

    @Column(name = "변경전_본부", length = 10)
    private String change_HeadquartersCode;

    @Column(name = "변경전_지점", length = 10)
    private String change_SubBranchCode;

    @Column(name = "변경전_팀", length = 10)
    private String change_Team;

    @Column(name = "변경전_직책", length = 10)
    private String change;

    @Column(name = "변경전_MP사번", length = 10)
    private String change_MP;

    @Column(name = "변경전_MT사번", length = 10)
    private String change_MT;

    @Column(name = "요청서류명", length = 100)
    private String DocumentName;

    @Column(name = "요청서류경로", length = 150)
    private String Document;

    @Column(name = "적용일자", length = 8)
    private String applyDate;

    @Column(name = "변경구분", length = 2)
    private String changeType;

    @Column(name = "변경후_직책", length = 10)
    private String change2;

    @Column(name = "변경후_본부", length = 10)
    private String change_HeadquartersCode2;

    @Column(name = "변경후_지점", length = 10)
    private String change_SubBranchCode2;

    @Column(name = "변경후_팀", length = 10)
    private String change_Team2;

    @Column(name = "변경후_MT사번", length = 10)
    private String change_MT2;

    @Column(name = "위임월", length = 6)
    private String colUnnamed;

    @Column(name = "승인상태", length = 2)
    private String Status;

    @Column(name = "승인일자", length = 8)
    private String approvalDate;

    @Column(name = "승인자사번", length = 10)
    private String approver;

    @Column(name = "비고", length = 300)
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
        private String requestDate;
        private String employeeCode;
    }
}