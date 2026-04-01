package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_시험마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeSHMaster.Id.class)
public class EmployeeSHMaster {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @jakarta.persistence.Id
    @Column(name = "시험년월", length = 6)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "시험명", length = 80)
    private String Name;

    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "접수보험사", length = 10)
    private String InsuranceCompany;

    @Column(name = "시험일자", length = 8)
    private String DateValue;

    @Column(name = "신청시작일자", length = 8)
    private String applicationStartDate;

    @Column(name = "신청종료일자", length = 8)
    private String applicationEndDate;

    @Column(name = "정원", length = 5)
    private String colUnnamed2;

    @Column(name = "비고", length = 500)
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
        private Integer serialNumber;
        private String colUnnamed;
        private String Name;
    }
}