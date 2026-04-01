package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원_원천징수")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeWithholdingCollection2 {

    @Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @Column(name = "지급년월", length = 8)
    private String payment;

    @Column(name = "귀속년월", length = 8)
    private String colUnnamed;

    @Column(name = "사원코드", length = 20)
    private String employeeCode;

    @Column(name = "성명", length = 100)
    private String Name;

    @Column(name = "주민번호", length = 13)
    private String residentNumber;

    @Column(name = "과표")
    private Long colUnnamed2;

    @Column(name = "소득세")
    private Long incomeTax;

    @Column(name = "주민세")
    private Long residentTax;

    @Column(name = "세액계")
    private Long colUnnamed3;

    @Column(name = "내외국인", columnDefinition = "char(1)")
    private String colUnnamed4;

    @Column(name = "등록자", length = 30)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Column(name = "수정사원코드", length = 20)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}