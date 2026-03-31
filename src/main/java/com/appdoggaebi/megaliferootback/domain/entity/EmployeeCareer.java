package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원경력정보")
@IdClass(EmployeeCareer.Id.class)
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeCareer {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 9)
    private String employeeCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "사원코드", insertable = false, updatable = false)
    private Employee employee;

    @jakarta.persistence.Id
    @Column(name = "직장명", length = 30)
    private String workplaceName;

    @jakarta.persistence.Id
    @Column(name = "근무시작일자", length = 10)
    private String workStartDate;

    @Column(name = "근무종료일자", length = 10)
    private String workEndDate;

    @Column(name = "직위", length = 20)
    private String position;

    @Column(name = "부서", length = 20)
    private String department;

    @Column(name = "담당업무", length = 50)
    private String duties;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "등록자")
    private Employee registrar;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String employeeCode;
        private String workplaceName;
        private String workStartDate;
    }
}
