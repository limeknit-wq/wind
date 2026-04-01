package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "사원조직이동_20191113$")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeOrganizationOD20191113.Id.class)
public class EmployeeOrganizationOD20191113 {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 255)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "사원명", length = 255)
    private String employeeName;

    @jakarta.persistence.Id
    @Column(name = "변경전 지점", length = 255)
    private String changeSubBranchCode;

    @jakarta.persistence.Id
    @Column(name = "변경후지점 ", length = 255)
    private String changeSubBranchCode2;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String employeeCode;
        private String employeeName;
        private String changeSubBranchCode;
        private String changeSubBranchCode2;
    }
}