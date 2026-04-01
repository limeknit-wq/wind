package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_내근_계약직관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeNGContractJManagement.Id.class)
public class EmployeeNGContractJManagement {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "계약시작일", length = 8)
    private String contract;

    @jakarta.persistence.Id
    @Column(name = "계약종료일", length = 8)
    private String contract2;

    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @Column(name = "형태", length = 2)
    private String colUnnamed;

    @Column(name = "직책코드", length = 10)
    private String positionCode;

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
        private String contract;
        private String contract2;
    }
}