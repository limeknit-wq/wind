package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "점포_원수사등록지사코드_200625")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(StoreOSSRegistrationBranchCode200625.Id.class)
public class StoreOSSRegistrationBranchCode200625 {

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "등록지사코드", length = 50)
    private String registrationBranchCode;

    @jakarta.persistence.Id
    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "위임일", length = 8)
    private String colUnnamed;

    @Column(name = "관리지점명", length = 100)
    private String managementSubBranchName;

    @Column(name = "보험사지점명", length = 120)
    private String insuranceCompanySubBranchName;

    @Column(name = "관리지점장", length = 120)
    private String managementSubBranchCode;

    @Column(name = "관리지점장코드", length = 10)
    private String managementSubBranchCodeCode;

    @Column(name = "담당총무", length = 50)
    private String colUnnamed2;

    @Column(name = "휴대폰", length = 50)
    private String mobile;

    @Column(name = "연락처", length = 50)
    private String colUnnamed3;

    @Column(name = "FAX", length = 50)
    private String fax;

    @Column(name = "아이디", length = 50)
    private String colUnnamed4;

    @Column(name = "패스워드", length = 50)
    private String colUnnamed5;

    @Column(name = "인증번호", length = 50)
    private String PolicyNumber;

    @Column(name = "설계매니저", length = 200)
    private String colUnnamed6;

    @Column(name = "비고", length = 500)
    private String remarks;

    @Column(name = "과거조직코드", length = 10)
    private String previousOrganizationCode;

    @Column(name = "과거점포코드", length = 10)
    private String previousStoreCode;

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
        private String registrationBranchCode;
        private String registerEmployeeCode;
        private LocalDateTime registerDate;
    }
}