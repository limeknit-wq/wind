package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_산재보험업로드")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeSJInsuranceUpload.Id.class)
public class EmployeeSJInsuranceUpload {

    @jakarta.persistence.Id
    @Column(name = "처리대상월", length = 6)
    private String processing;

    @jakarta.persistence.Id
    @Column(name = "처리일자", length = 8)
    private String processDate;

    @jakarta.persistence.Id
    @Column(name = "신청구분", length = 2)
    private String applicationCategory;

    @Column(name = "제목", length = 50)
    private String title;

    @Column(name = "파일명1", length = 100)
    private String fileName1;

    @Column(name = "파일명2", length = 100)
    private String fileName2;

    @Column(name = "파일명3", length = 100)
    private String fileName3;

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
        private String processing;
        private String processDate;
        private String applicationCategory;
    }
}