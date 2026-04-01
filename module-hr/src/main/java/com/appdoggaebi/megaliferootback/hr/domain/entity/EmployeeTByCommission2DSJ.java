package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원_특별위촉대상자")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeTByCommission2DSJ {

    @Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "입사일자", length = 8)
    private String joinDate;

    @Column(name = "채무액")
    private Long colUnnamed;

    @Column(name = "기타", length = 200)
    private String etc;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}