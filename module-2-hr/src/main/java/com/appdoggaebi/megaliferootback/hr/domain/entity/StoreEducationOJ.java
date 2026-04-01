package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "점포_교육일정")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class StoreEducationOJ {

    @Id
    @Column(name = "교육번호")
    private Long educationNumber;

    @Column(name = "교육과정명", length = 200)
    private String educationCourseName;

    @Column(name = "교육유형", length = 10)
    private String educationType;

    @Column(name = "교육대상", length = 10)
    private String education;

    @Column(name = "교육시작일", length = 10)
    private String education2;

    @Column(name = "교육종료일", length = 10)
    private String education3;

    @Column(name = "교육등록일", length = 8)
    private String educationRegistration;

    @Column(name = "교육시간", length = 20)
    private String education4;

    @Column(name = "교육강사", length = 200)
    private String education5;

    @Column(name = "파일명", length = 100)
    private String fileName;

    @Column(name = "파일경로", length = 200)
    private String filePath;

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