package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_설계사신용조회")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeSGSSOJH.Id.class)
public class EmployeeSGSSOJH {

    @jakarta.persistence.Id
    @Column(name = "주민번호", length = 13)
    private String residentNumber;

    @jakarta.persistence.Id
    @Column(name = "신용조회일", length = 8)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "지점코드", length = 10)
    private String subBranchCode;

    @Column(name = "사원명", length = 20)
    private String employeeName;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "신용등급", length = 10)
    private String Grade;

    @Column(name = "특이사항", length = 1000)
    private String Matter;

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
        private String residentNumber;
        private String colUnnamed;
        private Long serialNumber;
    }
}