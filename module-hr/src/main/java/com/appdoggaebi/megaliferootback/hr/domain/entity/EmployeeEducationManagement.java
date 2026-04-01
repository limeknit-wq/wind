package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_교육관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeEducationManagement.Id.class)
public class EmployeeEducationManagement {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "교육구분", length = 3)
    private String educationCategory;

    @Column(name = "교육년월", length = 6)
    private String education;

    @Column(name = "입과일", length = 8)
    private String colUnnamed;

    @Column(name = "수료일", length = 8)
    private String colUnnamed2;

    @Column(name = "수료여부", length = 1)
    private String Yn;

    @Column(name = "수료처리일시")
    private LocalDateTime Processing;

    @Column(name = "교육취소", length = 1)
    private String education2;

    @Column(name = "취소사유", length = 200)
    private String colUnnamed3;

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
        private Long serialNumber;
        private String requestDate;
        private String employeeCode;
        private String educationCategory;
    }
}