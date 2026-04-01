package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_계약해지통보")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeContractHJTB.Id.class)
public class EmployeeContractHJTB {

    @jakarta.persistence.Id
    @Column(name = "기준년월", length = 6)
    private String baseMonth;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "해촉예정일", length = 8)
    private String colUnnamed;

    @Column(name = "소명일", length = 8)
    private String Name;

    @Column(name = "해지통보사유", length = 2)
    private String colUnnamed2;

    @Column(name = "상태", length = 2)
    private String status;

    @Column(name = "등록구분", length = 20)
    private String registrationCategory;

    @Column(name = "승인사원코드", length = 10)
    private String approvalEmployeeCode;

    @Column(name = "해지승인일자", length = 8)
    private String ApprovalDate;

    @Column(name = "발행여부", length = 1)
    private String Yn;

    @Column(name = "발행일자", length = 8)
    private String DateValue;

    @Column(name = "발행자_사원코드", length = 10)
    private String EmployeeCode2;

    @Column(name = "인사반영여부", length = 1)
    private String Yn2;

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
        private String baseMonth;
        private String employeeCode;
    }
}