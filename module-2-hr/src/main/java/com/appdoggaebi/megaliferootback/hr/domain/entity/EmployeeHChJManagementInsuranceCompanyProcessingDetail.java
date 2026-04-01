package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_해촉자관리_보험사처리_상세")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeHChJManagementInsuranceCompanyProcessingDetail.Id.class)
public class EmployeeHChJManagementInsuranceCompanyProcessingDetail {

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

    @jakarta.persistence.Id
    @Column(name = "해촉사원코드", length = 10)
    private String EmployeeCode;

    @Column(name = "등록구분", length = 2)
    private String registrationCategory;

    @Column(name = "제휴사최종해촉일", length = 8)
    private String partnerCompany;

    @Column(name = "보험사처리여부", length = 1)
    private String insuranceCompanyProcessingYn;

    @Column(name = "처리일자", length = 8)
    private String processDate;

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
        private String EmployeeCode;
    }
}