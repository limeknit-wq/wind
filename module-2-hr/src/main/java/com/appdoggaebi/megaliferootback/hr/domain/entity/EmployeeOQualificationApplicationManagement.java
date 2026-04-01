package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_유자격신청관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeOQualificationApplicationManagement.Id.class)
public class EmployeeOQualificationApplicationManagement {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @jakarta.persistence.Id
    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "신청구분", length = 10)
    private String applicationCategory;

    @jakarta.persistence.Id
    @Column(name = "신청항목", length = 10)
    private String applicationItem;

    @Column(name = "협회구분", length = 10)
    private String Category;

    @Column(name = "협회반영일", length = 8)
    private String colUnnamed;

    @Column(name = "조회가능일", length = 8)
    private String colUnnamed2;

    @Column(name = "변경전_협회지점코드", length = 20)
    private String change_SubBranchCode;

    @Column(name = "변경전_협회지점명", length = 100)
    private String change_SubBranchName;

    @Column(name = "변경후_협회지점코드", length = 20)
    private String change_SubBranchCode2;

    @Column(name = "신청보험사", length = 10)
    private String applicationInsuranceCompany;

    @Column(name = "우편발송일", length = 8)
    private String mail;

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
        private Integer serialNumber;
        private String requestDate;
        private String employeeCode;
        private String applicationCategory;
        private String applicationItem;
    }
}