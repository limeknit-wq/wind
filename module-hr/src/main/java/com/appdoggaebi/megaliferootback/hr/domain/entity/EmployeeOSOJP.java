package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_인사일정표")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeOSOJP.Id.class)
public class EmployeeOSOJP {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @jakarta.persistence.Id
    @Column(name = "일정구분", length = 10)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "일정년월", length = 6)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "차수")
    private Integer colUnnamed2;

    @Column(name = "처리일자", length = 8)
    private String processDate;

    @Column(name = "신청시작일자", length = 8)
    private String applicationStartDate;

    @Column(name = "신청종료일자", length = 8)
    private String applicationEndDate;

    @Column(name = "접수명", length = 100)
    private String Name;

    @Column(name = "달력표기일자", length = 8)
    private String DateValue;

    @Column(name = "달력표기", length = 60)
    private String colUnnamed3;

    @Column(name = "비고", length = 300)
    private String remarks;

    @Column(name = "본사서류도착일", length = 8)
    private String Document;

    @Column(name = "이사회승인일", length = 8)
    private String colUnnamed4;

    @Column(name = "색상", length = 10)
    private String colUnnamed5;

    @Column(name = "이관_일련번호")
    private Integer transferSerialNumber;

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
        private Integer serialNumber;
        private String Category;
        private String colUnnamed;
        private String insuranceCompanyCode;
        private Integer colUnnamed2;
    }
}