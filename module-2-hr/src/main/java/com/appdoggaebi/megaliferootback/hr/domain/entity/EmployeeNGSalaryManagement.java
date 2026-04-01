package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_내근_급여관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeNGSalaryManagement.Id.class)
public class EmployeeNGSalaryManagement {

    @jakarta.persistence.Id
    @Column(name = "급여일련번호")
    private Integer salarySerialNumber;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "입사일자", length = 8)
    private String joinDate;

    @Column(name = "근속년수")
    private Integer colUnnamed;

    @Column(name = "근로계약시작일자", length = 8)
    private String ContractStartDate;

    @Column(name = "근로계약종료일자", length = 8)
    private String ContractEndDate;

    @Column(name = "급여")
    private Long salary;

    @Column(name = "갱신일자", length = 8)
    private String DateValue;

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
        private Integer salarySerialNumber;
        private String employeeCode;
    }
}