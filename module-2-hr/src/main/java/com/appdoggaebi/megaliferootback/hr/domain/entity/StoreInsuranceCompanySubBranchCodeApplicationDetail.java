package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "점포_보험사지점코드신청_상세")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(StoreInsuranceCompanySubBranchCodeApplicationDetail.Id.class)
public class StoreInsuranceCompanySubBranchCodeApplicationDetail {

    @jakarta.persistence.Id
    @Column(name = "상세일련번호")
    private Integer detailSerialNumber;

    @jakarta.persistence.Id
    @Column(name = "신청일련번호")
    private Integer applicationSerialNumber;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "신청구분", length = 2)
    private String applicationCategory;

    @Column(name = "보험사별상세", length = 50)
    private String insuranceCompanyByDetail;

    @Column(name = "지점코드", length = 20)
    private String subBranchCode;

    @Column(name = "지점장명", length = 50)
    private String subBranchCodeName;

    @Column(name = "지점장사원코드", length = 10)
    private String subBranchCodeEmployeeCode;

    @Column(name = "지점장위촉코드", length = 50)
    private String subBranchCodeCommission2Code;

    @Column(name = "신청여부", length = 1)
    private String applicationYn;

    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @Column(name = "서류제출여부", length = 1)
    private String documentSubmissionYn;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "본사처리상태", length = 10)
    private String ProcessingStatus;

    @Column(name = "본사처리내용", length = 100)
    private String ProcessingContent;

    @Column(name = "본사처리완료예정일", length = 8)
    private String Processing;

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
        private Integer detailSerialNumber;
        private Integer applicationSerialNumber;
        private String insuranceCompanyCode;
    }
}