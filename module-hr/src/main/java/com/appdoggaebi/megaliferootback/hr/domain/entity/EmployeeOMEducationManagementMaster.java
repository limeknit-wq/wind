package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_의무교육관리_마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeOMEducationManagementMaster.Id.class)
public class EmployeeOMEducationManagementMaster {

    @jakarta.persistence.Id
    @Column(name = "신청년도", length = 4)
    private String applicationYear;

    @jakarta.persistence.Id
    @Column(name = "신청분기", length = 1)
    private String application;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 10)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "교육구분", length = 2)
    private String educationCategory;

    @Column(name = "입과대상인원")
    private Integer colUnnamed;

    @Column(name = "수료인원")
    private Integer colUnnamed2;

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
        private String applicationYear;
        private String application;
        private String subBranchCode;
        private String educationCategory;
    }
}