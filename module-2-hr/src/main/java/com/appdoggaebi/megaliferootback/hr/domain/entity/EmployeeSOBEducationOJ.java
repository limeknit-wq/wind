package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원_사이버교육일정")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeSOBEducationOJ {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "교육일자", length = 8)
    private String educationDateValue;

    @Column(name = "교육시작시간", length = 4)
    private String education;

    @Column(name = "교육종료시간", length = 4)
    private String education2;

    @Column(name = "교육과정", length = 250)
    private String educationCourse;

    @Column(name = "교육내용", length = 500)
    private String educationContent;

    @Column(name = "교육장소", length = 100)
    private String education3;

    @Column(name = "교육신청기간시작", length = 8)
    private String educationApplication;

    @Column(name = "교육신청기간종료", length = 8)
    private String educationApplication2;

    @Column(name = "교육신청최대인원수")
    private Integer educationApplication3;

    @Column(name = "신청대상자", length = 50)
    private String application;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}