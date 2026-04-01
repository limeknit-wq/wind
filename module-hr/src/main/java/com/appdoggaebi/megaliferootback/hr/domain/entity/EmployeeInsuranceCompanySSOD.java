package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_보험사소속이동")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeInsuranceCompanySSOD.Id.class)
public class EmployeeInsuranceCompanySSOD {

    @jakarta.persistence.Id
    @Column(name = "신청일련번호")
    private Integer applicationSerialNumber;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "신청년월", length = 6)
    private String application;

    @jakarta.persistence.Id
    @Column(name = "신청차수")
    private Integer application2;

    @Column(name = "마감여부", length = 1)
    private String closingYn;

    @Column(name = "마감사원코드", length = 10)
    private String closingEmployeeCode;

    @Column(name = "비고", length = 300)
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
        private Integer applicationSerialNumber;
        private String insuranceCompanyCode;
        private String application;
        private Integer application2;
    }
}