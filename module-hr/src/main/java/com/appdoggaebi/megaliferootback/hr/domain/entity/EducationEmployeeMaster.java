package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "교육_사원마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EducationEmployeeMaster {

    @Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "사원명", length = 100)
    private String employeeName;

    @Column(name = "성별", length = 10)
    private String gender;

    @Column(name = "생년월일", length = 10)
    private String birthDate;

    @Column(name = "휴대폰", length = 15)
    private String mobile;

    @Column(name = "입사일자", length = 10)
    private String joinDate;

    @Column(name = "퇴직일자", length = 10)
    private String resignDate;

    @Column(name = "사원구분", length = 10)
    private String employeeType;

    @Column(name = "재직구분", length = 10)
    private String employmentType;

    @Column(name = "직급코드", length = 10)
    private String positionGradeCode;

    @Column(name = "이메일", length = 100)
    private String email;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}