package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_해촉자관리_보험사처리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeHChJManagementInsuranceCompanyProcessing.Id.class)
public class EmployeeHChJManagementInsuranceCompanyProcessing {

    @jakarta.persistence.Id
    @Column(name = "해촉보험사처리_일련번호")
    private Integer InsuranceCompanyProcessing_SerialNumber;

    @jakarta.persistence.Id
    @Column(name = "해촉년월", length = 6)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "해촉차수")
    private Integer colUnnamed2;

    @Column(name = "해촉접수명", length = 100)
    private String Name;

    @Column(name = "신청시작일자", length = 8)
    private String applicationStartDate;

    @Column(name = "신청종료일자", length = 8)
    private String applicationEndDate;

    @Column(name = "비고", length = 500)
    private String remarks;

    @Column(name = "제휴사_해촉건수")
    private Integer partnerCompany_Count;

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
        private Integer InsuranceCompanyProcessing_SerialNumber;
        private String colUnnamed;
        private String insuranceCompanyCode;
        private Integer colUnnamed2;
    }
}