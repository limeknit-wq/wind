package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_정보보호담당자")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskInfoBHDDJ.Id.class)
public class RiskInfoBHDDJ {

    @jakarta.persistence.Id
    @Column(name = "년도", length = 4)
    private String year;

    @jakarta.persistence.Id
    @Column(name = "분기", length = 1)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "소속지점코드", length = 10)
    private String SubBranchCode;

    @Column(name = "책임자사원코드", length = 10)
    private String EmployeeCode;

    @Column(name = "책임자사원명", length = 30)
    private String EmployeeName;

    @Column(name = "책임자직책", length = 10)
    private String colUnnamed2;

    @Column(name = "관리자사원코드", length = 10)
    private String managerEmployeeCode;

    @Column(name = "관리자사원명", length = 30)
    private String managerEmployeeName;

    @Column(name = "관리자직책", length = 10)
    private String manager;

    @Column(name = "담당자사원코드", length = 10)
    private String managerEmployeeCode2;

    @Column(name = "담당자사원명", length = 30)
    private String managerEmployeeName2;

    @Column(name = "담당자직책", length = 10)
    private String manager2;

    @Column(name = "점검일자", length = 8)
    private String DateValue;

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
        private String year;
        private String colUnnamed;
        private String SubBranchCode;
    }
}