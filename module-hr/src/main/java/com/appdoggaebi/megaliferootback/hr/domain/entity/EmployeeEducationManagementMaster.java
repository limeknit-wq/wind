package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_교육관리_마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeEducationManagementMaster.Id.class)
public class EmployeeEducationManagementMaster {

    @jakarta.persistence.Id
    @Column(name = "교육년월", length = 6)
    private String education;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 10)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "교육구분", length = 3)
    private String educationCategory;

    @Column(name = "입과대상인원")
    private Integer colUnnamed;

    @Column(name = "수료인원")
    private Integer colUnnamed2;

    @Column(name = "출석부파일명", length = 100)
    private String FileName;

    @Column(name = "출석부파일경로", length = 200)
    private String FilePath;

    @Column(name = "업로드날짜", length = 8)
    private String upload;

    @Column(name = "최종승인", length = 1)
    private String colUnnamed3;

    @Column(name = "승인사원코드", length = 10)
    private String EmployeeCode;

    @Column(name = "승인일자", length = 8)
    private String approvalDate;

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
        private String education;
        private String subBranchCode;
        private String educationCategory;
    }
}