package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_교육이수이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeEducationCompletionHistory.Id.class)
public class EmployeeEducationCompletionHistory {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호", length = 20)
    private String serialNumber;

    @Column(name = "교육과정명", length = 50)
    private String educationCourseName;

    @Column(name = "자격증번호", length = 20)
    private String certificateNumber;

    @Column(name = "취득일", length = 8)
    private String acquisition;

    @Column(name = "교육기관", length = 50)
    private String education;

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
        private String employeeCode;
        private String serialNumber;
    }
}