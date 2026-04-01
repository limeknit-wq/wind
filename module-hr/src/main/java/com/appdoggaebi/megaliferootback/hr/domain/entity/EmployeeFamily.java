package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_가족관계")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeFamily.Id.class)
public class EmployeeFamily {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "가족관계", length = 10)
    private String familyRelation;

    @jakarta.persistence.Id
    @Column(name = "가족명", length = 30)
    private String familyName;

    @Column(name = "생년월일", length = 8)
    private String birthDate;

    @Column(name = "성별", length = 1)
    private String gender;

    @Column(name = "동거여부", length = 3)
    private String cohabitationYn;

    @Column(name = "학력", length = 10)
    private String education;

    @Column(name = "직업", length = 100)
    private String occupation;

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
        private String familyRelation;
        private String familyName;
    }
}