package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_사이버교육신청자정보")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeSOBEducationApplicationJInfo.Id.class)
public class EmployeeSOBEducationApplicationJInfo {

    @jakarta.persistence.Id
    @Column(name = "교육일정게시판IDX")
    private Long educationIDX;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "연락처", length = 15)
    private String colUnnamed;

    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @Column(name = "신청결과", length = 1)
    private String applicationResult;

    @Column(name = "반영결과", length = 1)
    private String Result;

    @Column(name = "비고", length = 100)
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
        private Long educationIDX;
        private Long serialNumber;
    }
}