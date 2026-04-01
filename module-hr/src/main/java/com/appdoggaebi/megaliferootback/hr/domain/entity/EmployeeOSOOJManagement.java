package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_인사유의자관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeOSOOJManagement.Id.class)
public class EmployeeOSOOJManagement {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "인사유의등록일자", length = 8)
    private String registerDateAlt;

    @Column(name = "작업일자", length = 8)
    private String workDate;

    @Column(name = "주민번호", length = 13)
    private String residentNumber;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "유의내용", length = 200)
    private String Content;

    @Column(name = "사전통보", length = 2)
    private String colUnnamed;

    @Column(name = "심의_1차", length = 200)
    private String review_1;

    @Column(name = "최종결과", length = 2)
    private String Result;

    @Column(name = "비고", length = 200)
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
        private Long serialNumber;
        private String employeeCode;
    }
}