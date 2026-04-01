package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "점포_교육결과")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(StoreEducationResult.Id.class)
public class StoreEducationResult {

    @jakarta.persistence.Id
    @Column(name = "교육번호")
    private Long educationNumber;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "재적인원")
    private Integer colUnnamed;

    @Column(name = "교육수료인원")
    private Integer education;

    @Column(name = "교육완료일", length = 8)
    private String education2;

    @Column(name = "파일명", length = 200)
    private String fileName;

    @Column(name = "진행상태", length = 2)
    private String progressStatus;

    @Column(name = "본사승인일자", length = 8)
    private String ApprovalDate;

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
        private Long educationNumber;
        private String storeCode;
        private String employeeCode;
    }
}