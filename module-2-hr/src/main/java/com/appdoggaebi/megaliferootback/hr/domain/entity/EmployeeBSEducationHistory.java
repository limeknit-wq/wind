package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_보수교육이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeBSEducationHistory.Id.class)
public class EmployeeBSEducationHistory {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "보수교육구분", length = 10)
    private String EducationCategory;

    @jakarta.persistence.Id
    @Column(name = "보수교육년월", columnDefinition = "nchar(10)")
    private String Education;

    @jakarta.persistence.Id
    @Column(name = "보수교육시작일", length = 8)
    private String Education2;

    @jakarta.persistence.Id
    @Column(name = "보수교육종료일", length = 8)
    private String Education3;

    @Column(name = "보수교육종류", length = 2)
    private String EducationKind;

    @Column(name = "보수교육수료일", length = 8)
    private String Education4;

    @Column(name = "보수교육이수여부", length = 1)
    private String TrainingCompletedYn;

    @Column(name = "CI번호", length = 50)
    private String cINumber;

    @Column(name = "말소여부", length = 1)
    private String Yn;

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
        private String EducationCategory;
        private String Education;
        private String Education2;
        private String Education3;
    }
}