package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_JW_월별미달성자_인사변경반영")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeJWMonthlyMDSJOSChangeBO.Id.class)
public class EmployeeJWMonthlyMDSJOSChangeBO {

    @jakarta.persistence.Id
    @Column(name = "집계년월", length = 6)
    private String summary;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "인사적용일자", length = 8)
    private String ApplyDate;

    @Column(name = "멘토사원코드", length = 10)
    private String mentorEmployeeCode;

    @Column(name = "인사변경대상여부", length = 1)
    private String ChangeYn;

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
        private String summary;
        private String employeeCode;
    }
}