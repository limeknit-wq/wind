package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_전출입관리_백업")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeTransferManagementBO.Id.class)
public class EmployeeTransferManagementBO {

    @jakarta.persistence.Id
    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "진행상태", length = 2)
    private String progressStatus;

    @jakarta.persistence.Id
    @Column(name = "이동구분", length = 2)
    private String moveType;

    @jakarta.persistence.Id
    @Column(name = "직상점포코드_이동", length = 10)
    private String directStoreCodeMove;

    @jakarta.persistence.Id
    @Column(name = "직상점포코드_현재", length = 10)
    private String directStoreCodeCurrent;

    @jakarta.persistence.Id
    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "재직구분", length = 10)
    private String employmentType;

    @Column(name = "보유계약건")
    private Integer retainedContractCount;

    @Column(name = "수금이관여부", length = 2)
    private String collectionTransferYn;

    @Column(name = "첨부파일명", length = 200)
    private String attachmentFileName;

    @Column(name = "첨부파일경로", length = 200)
    private String attachmentFilePath;

    @Column(name = "사업단승인사원코드", length = 10)
    private String businessUnitApprovalEmployeeCode;

    @Column(name = "사업단승인일자", length = 8)
    private String businessUnitCodeApprovalDate;

    @Column(name = "본사승인사원코드", length = 10)
    private String headOfficeApprovalEmployeeCode;

    @Column(name = "본사승인일자", length = 8)
    private String ApprovalDate;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "신청구분", length = 2)
    private String applicationCategory;

    @Column(name = "변경사유", length = 2)
    private String change;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String requestDate;
        private String employeeCode;
        private String progressStatus;
        private String moveType;
        private String directStoreCodeMove;
        private String directStoreCodeCurrent;
        private String registerEmployeeCode;
    }
}