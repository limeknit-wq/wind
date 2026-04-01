package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "점포_보험사담당자")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(StoreInsuranceCompanyDDJ.Id.class)
public class StoreInsuranceCompanyDDJ {

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "보험사등록대리점코드", length = 10)
    private String insuranceCompanyRegistrationCode;

    @Column(name = "보험사등록대리점명", length = 100)
    private String insuranceCompanyRegistrationName;

    @Column(name = "보험사관리부점명", length = 100)
    private String insuranceCompanyManagementName;

    @Column(name = "보험사지점장명", length = 30)
    private String insuranceCompanySubBranchCodeName;

    @Column(name = "보험사지점장연락처", length = 15)
    private String insuranceCompanySubBranchCode;

    @Column(name = "보험사업무지원담당1", length = 30)
    private String insuranceCompany1;

    @Column(name = "보험사업무지원담당2", length = 30)
    private String insuranceCompany2;

    @Column(name = "보험사업무지원담당3", length = 30)
    private String insuranceCompany3;

    @Column(name = "보험사연락처", length = 50)
    private String insuranceCompany;

    @Column(name = "보험사팩스번호", length = 50)
    private String insuranceCompanyFaxNumber;

    @Column(name = "보험사우편번호", length = 6)
    private String insuranceCompanyZipCode;

    @Column(name = "보험사주소", length = 200)
    private String insuranceCompany4;

    @Column(name = "개설일자", length = 8)
    private String openDate;

    @Column(name = "폐쇄일자", length = 8)
    private String DateValue;

    @Column(name = "비고", length = 50)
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
        private String storeCode;
        private String insuranceCompanyCode;
    }
}