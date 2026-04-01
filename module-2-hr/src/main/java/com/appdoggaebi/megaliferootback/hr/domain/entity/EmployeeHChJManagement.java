package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_해촉자관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeHChJManagement.Id.class)
public class EmployeeHChJManagement {

    @jakarta.persistence.Id
    @Column(name = "해촉일련번호")
    private Integer SerialNumber;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "해촉신청일", length = 8)
    private String Application;

    @Column(name = "해촉요청일", length = 8)
    private String colUnnamed;

    @Column(name = "최종해촉일", length = 8)
    private String colUnnamed2;

    @Column(name = "사업단_처리상태", length = 3)
    private String businessUnitCode_ProcessingStatus;

    @Column(name = "사업단_승인사원코드", length = 10)
    private String businessUnitCode_EmployeeCode;

    @Column(name = "사업단_승인일자", length = 8)
    private String businessUnitCode_ApprovalDate;

    @Column(name = "사업단_처리사유", length = 500)
    private String businessUnitCode_Processing;

    @Column(name = "본사_처리상태", length = 3)
    private String ProcessingStatus;

    @Column(name = "본사_승인사원코드", length = 10)
    private String employeeCodeAlt;

    @Column(name = "본사_승인일자", length = 8)
    private String ApprovalDate;

    @Column(name = "본사_처리사유", length = 500)
    private String Processing;

    @Column(name = "해촉서류_파일명", length = 100)
    private String Document_FileName;

    @Column(name = "해촉서류_파일경로", length = 200)
    private String Document_FilePath;

    @Column(name = "생보수금사원코드", length = 10)
    private String CollectionEmployeeCode;

    @Column(name = "손보수금사원코드", length = 10)
    private String CollectionEmployeeCode2;

    @Column(name = "해촉구분", length = 3)
    private String Category;

    @Column(name = "해촉상세구분", length = 3)
    private String DetailType;

    @Column(name = "해촉사유", length = 500)
    private String colUnnamed3;

    @Column(name = "비고", length = 500)
    private String remarks;

    @Column(name = "해촉신청서제출여부", length = 1)
    private String ApplicationSubmissionYn;

    @Column(name = "내용증명제출여부", length = 1)
    private String contentNameSubmissionYn;

    @Column(name = "임직원원본여부", length = 1)
    private String Yn;

    @Column(name = "기타서류제출여부", length = 1)
    private String etcDocumentSubmissionYn;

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
        private Integer SerialNumber;
        private String employeeCode;
    }
}