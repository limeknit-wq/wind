package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_생손보협회등록말소이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeSSBHHRegistrationMSHistory.Id.class)
public class EmployeeSSBHHRegistrationMSHistory {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "협회구분", length = 10)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "협회등록일자", length = 8)
    private String associationRegisterDate;

    @Column(name = "교육수료일자", length = 8)
    private String educationDateValue;

    @Column(name = "작업일자", length = 8)
    private String workDate;

    @Column(name = "작업사원코드", length = 10)
    private String employeeCodeAlt;

    @Column(name = "등록당시점포코드", length = 10)
    private String registrationStoreCode;

    @Column(name = "협회말소일자", length = 8)
    private String DateValue;

    @Column(name = "협회말소구분", length = 10)
    private String Category2;

    @Column(name = "최초원수사", length = 10)
    private String colUnnamed;

    @Column(name = "등록지역", length = 30)
    private String registration;

    @Column(name = "등록번호", length = 20)
    private String registrationNumber;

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
        private String Category;
        private String associationRegisterDate;
    }
}