package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "준법_교육과정관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class ComplianceEducationCourseManagement {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "교육과정명", length = 3)
    private String educationCourseName;

    @Column(name = "교육유형", length = 3)
    private String educationType;

    @Column(name = "교육대상", length = 3)
    private String education;

    @Column(name = "교육시작일", length = 8)
    private String education2;

    @Column(name = "교육종료일", length = 8)
    private String education3;

    @Column(name = "시작시간", length = 6)
    private String colUnnamed;

    @Column(name = "종료시간", length = 6)
    private String colUnnamed2;

    @Column(name = "교육시간", length = 3)
    private String education4;

    @Column(name = "교육강사", length = 30)
    private String education5;

    @Column(name = "비고", length = 500)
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