package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_교육과정이수현황_상세")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskEducationCourseCompletionStatus2Detail.Id.class)
public class RiskEducationCourseCompletionStatus2Detail {

    @jakarta.persistence.Id
    @Column(name = "상세일련번호")
    private Integer detailSerialNumber;

    @jakarta.persistence.Id
    @Column(name = "마스터일련번호")
    private Integer masterSerialNumber;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "교육수료인원")
    private Long education;

    @Column(name = "교육일자", length = 8)
    private String educationDateValue;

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

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Integer detailSerialNumber;
        private Integer masterSerialNumber;
        private String storeCode;
    }
}