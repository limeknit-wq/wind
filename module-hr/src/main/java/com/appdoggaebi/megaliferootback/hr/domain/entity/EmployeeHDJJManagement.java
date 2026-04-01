package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_활동중지관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeHDJJManagement.Id.class)
public class EmployeeHDJJManagement {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @Column(name = "영업정지여부", length = 1)
    private String Yn;

    @Column(name = "활동중지사유", length = 2)
    private String BranchCode;

    @Column(name = "활동중지개월", length = 3)
    private String colUnnamed;

    @Column(name = "활동중지시작일", length = 8)
    private String colUnnamed2;

    @Column(name = "활동중지종료일", length = 8)
    private String colUnnamed3;

    @Column(name = "강제해제일자", length = 8)
    private String ReleaseDate;

    @Column(name = "강제해제처리자", length = 10)
    private String Processing;

    @Column(name = "연장신청일자", length = 8)
    private String requestDateAlt;

    @Column(name = "연장신청자", length = 10)
    private String Application;

    @Column(name = "첨부파일명", length = 50)
    private String attachmentFileName;

    @Column(name = "첨부파일경로", length = 100)
    private String attachmentFilePath;

    @Column(name = "활동중지해제일자", length = 8)
    private String ReleaseDate2;

    @Column(name = "승인상태", length = 2)
    private String Status;

    @Column(name = "승인사원코드", length = 10)
    private String approvalEmployeeCode;

    @Column(name = "비고", length = 100)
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
        private String requestDate;
    }
}