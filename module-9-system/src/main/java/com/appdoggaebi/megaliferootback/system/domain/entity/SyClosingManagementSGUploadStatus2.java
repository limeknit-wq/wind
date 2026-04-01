package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_마감관리_수금업로드_현황")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyClosingManagementSGUploadStatus2.Id.class)
public class SyClosingManagementSGUploadStatus2 {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "담당자", length = 50)
    private String manager;

    @Column(name = "작업일자_10", length = 2)
    private String workDate_10;

    @Column(name = "작업일자_20", length = 2)
    private String workDate_20;

    @Column(name = "작업일자_25", length = 2)
    private String workDate_25;

    @Column(name = "작업일자_최종", length = 2)
    private String workDate;

    @Column(name = "마감여부", length = 1)
    private String closingYn;

    @Column(name = "지사오픈여부", length = 1)
    private String branchCodeYn;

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
        private String performanceMonth;
        private String insuranceCompanyCode;
    }
}