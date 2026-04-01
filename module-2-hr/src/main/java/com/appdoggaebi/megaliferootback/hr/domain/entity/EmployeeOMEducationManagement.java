package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_의무교육관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeOMEducationManagement.Id.class)
public class EmployeeOMEducationManagement {

    @jakarta.persistence.Id
    @Column(name = "대상년도", length = 4)
    private String Year;

    @jakarta.persistence.Id
    @Column(name = "대상분기", length = 2)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "교육구분", length = 2)
    private String educationCategory;

    @jakarta.persistence.Id
    @Column(name = "대상사원코드", length = 10)
    private String EmployeeCode;

    @Column(name = "담당Mentor", length = 10)
    private String Mentor;

    @Column(name = "수료여부", length = 1)
    private String Yn;

    @Column(name = "수료일자", length = 8)
    private String DateValue;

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
        private String Year;
        private String colUnnamed;
        private String educationCategory;
        private String EmployeeCode;
    }
}