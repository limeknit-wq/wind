package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "준법_교육과정이수자")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ComplianceEducationCourseCompletionJ.Id.class)
public class ComplianceEducationCourseCompletionJ {

    @jakarta.persistence.Id
    @Column(name = "교육과정일련번호")
    private Long educationCourseSerialNumber;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "교육이수여부", length = 1)
    private String trainingCompletedYn;

    @Column(name = "이수확인파일명", length = 100)
    private String completionFileName;

    @Column(name = "이수확인파일경로", length = 200)
    private String completionFilePath;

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
        private Long educationCourseSerialNumber;
        private Long serialNumber;
    }
}