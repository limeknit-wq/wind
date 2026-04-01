package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_증명서발급승인")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeJNameSIssueSO.Id.class)
public class EmployeeJNameSIssueSO {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "발급일련번호")
    private Long issueSerialNumber;

    @jakarta.persistence.Id
    @Column(name = "발급구분", length = 10)
    private String issueCategory;

    @Column(name = "결재라인", length = 10)
    private String colUnnamed;

    @Column(name = "원결재사원코드", length = 10)
    private String EmployeeCode;

    @Column(name = "원결재자직책", length = 10)
    private String colUnnamed2;

    @Column(name = "실결재사원코드", length = 10)
    private String EmployeeCode2;

    @Column(name = "실결재자직책", length = 10)
    private String colUnnamed3;

    @Column(name = "결재상태", length = 10)
    private String Status;

    @Column(name = "결재일자", length = 8)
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
        private Long serialNumber;
        private Long issueSerialNumber;
        private String issueCategory;
    }
}