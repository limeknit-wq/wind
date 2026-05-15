package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_교육과정이수현황_마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskEducationCourseCompletionStatus2Master.Id.class)
public class RiskEducationCourseCompletionStatus2Master {

    @jakarta.persistence.Id
    @Column(name = "마스터일련번호")
    private Integer masterSerialNumber;

    @jakarta.persistence.Id
    @Column(name = "교육유형", length = 2)
    private String educationType;

    @jakarta.persistence.Id
    @Column(name = "교육대상", length = 2)
    private String education;

    @Column(name = "교육과정명", length = 80)
    private String educationCourseName;

    @Column(name = "교육시작일", length = 8)
    private String education2;

    @Column(name = "교육종료일", length = 8)
    private String education3;

    @Column(name = "시작시간", length = 10)
    private String colUnnamed;

    @Column(name = "종료시간", length = 10)
    private String colUnnamed2;

    @Column(name = "교육시간", length = 10)
    private String education4;

    @Column(name = "교육강사", length = 50)
    private String education5;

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

    @Column(name = "완료현황", length = 20)
    private String completionStatus;

    @Column(name = "파일명", length = 200)
    private String fileName;

    @Column(name = "파일경로", length = 500)
    private String filePath;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Integer masterSerialNumber;
        private String educationType;
        private String education;
    }
}