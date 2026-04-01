package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_위촉관리_신청")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeCommission2ManagementApplication.Id.class)
public class EmployeeCommission2ManagementApplication {

    @jakarta.persistence.Id
    @Column(name = "접수일련번호")
    private Integer SerialNumber;

    @jakarta.persistence.Id
    @Column(name = "신청일련번호")
    private Integer applicationSerialNumber;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "영문명", length = 50)
    private String Name;

    @Column(name = "보험사_지점코드", length = 20)
    private String insuranceCompany_SubBranchCode;

    @Column(name = "지점장코드", length = 10)
    private String subBranchCodeCode;

    @Column(name = "협회신청유무", length = 1)
    private String Application;

    @Column(name = "변액신청여부", length = 10)
    private String ApplicationYn;

    @Column(name = "경력증명서제출여부", length = 1)
    private String careerNameSubmissionYn;

    @Column(name = "사업단_처리상태코드", length = 10)
    private String businessUnitCode_ProcessingStatusCode;

    @Column(name = "사업단_처리내용", length = 100)
    private String businessUnitCode_ProcessingContent;

    @Column(name = "본사_처리상태코드", length = 10)
    private String ProcessingStatusCode;

    @Column(name = "본사_처리내용", length = 100)
    private String ProcessingContent;

    @Column(name = "신청자격", length = 5)
    private String applicationQualification;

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
        private Integer SerialNumber;
        private Integer applicationSerialNumber;
    }
}