package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원_제재이력_관리자집계")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeSanctionHistoryManagerSummary {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "직급구분", length = 2)
    private String positionGradeType;

    @Column(name = "직전일년누적점수")
    private Integer colUnnamed;

    @Column(name = "총전체누적점수")
    private Integer colUnnamed2;

    @Column(name = "최종처분이후누적점수")
    private Integer colUnnamed3;

    @Column(name = "최종집계일자")
    private LocalDateTime SummaryDateValue;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}