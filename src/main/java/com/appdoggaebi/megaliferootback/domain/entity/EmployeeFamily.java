package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원가족정보")
@IdClass(EmployeeFamily.Id.class)
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeFamily {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 9)
    private String employeeCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "사원코드", insertable = false, updatable = false)
    private Employee employee;

    @jakarta.persistence.Id
    @Column(name = "주민번호", length = 13)
    private String residentNumber;

    @Column(name = "성명", length = 30)
    private String name;

    @Column(name = "생년월일", length = 10)
    private String birthDate;

    @Column(name = "생일구분", length = 2)
    private String birthdayType;

    @Column(name = "관계", length = 20)
    private String relationship;

    @Column(name = "직업", length = 30)
    private String occupation;

    @Column(name = "학력", length = 20)
    private String education;

    @Column(name = "동거구분", length = 10)
    private String cohabitationType;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "등록자")
    private Employee registrar;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String employeeCode;
        private String residentNumber;
    }
}
