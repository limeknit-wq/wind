package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_교육신청")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsEducationApplication.Id.class)
public class IsEducationApplication {

    @jakarta.persistence.Id
    @Column(name = "일정_일련번호")
    private Long SerialNumber;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "등록사원", length = 10)
    private String registrationEmployee;

    @jakarta.persistence.Id
    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @jakarta.persistence.Id
    @Column(name = "수정사원", length = 10)
    private String Employee;

    @jakarta.persistence.Id
    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "참석여부", length = 1)
    private String Yn;

    @Column(name = "연락처", length = 20)
    private String colUnnamed;

    @Column(name = "비고", length = 500)
    private String remarks;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long SerialNumber;
        private String employeeCode;
        private String registrationEmployee;
        private LocalDateTime registerDate;
        private String Employee;
        private LocalDateTime modifyDate;
    }
}