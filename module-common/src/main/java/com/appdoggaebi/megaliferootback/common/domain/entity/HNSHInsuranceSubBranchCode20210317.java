package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "하나손해보험지점코드_20210317")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(HNSHInsuranceSubBranchCode20210317.Id.class)
public class HNSHInsuranceSubBranchCode20210317 {

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 255)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "점포명", length = 255)
    private String storeName;

    @jakarta.persistence.Id
    @Column(name = "보험사", length = 255)
    private String insuranceCompany;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 255)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "관리지점명", length = 255)
    private String managementSubBranchName;

    @jakarta.persistence.Id
    @Column(name = "보험사지점명", length = 255)
    private String insuranceCompanySubBranchName;

    @jakarta.persistence.Id
    @Column(name = "지점장명", length = 255)
    private String subBranchCode장Name;

    @jakarta.persistence.Id
    @Column(name = "지점장연락처", length = 255)
    private String subBranchCode장연락처;

    @jakarta.persistence.Id
    @Column(name = "총무", length = 255)
    private String 총무;

    @jakarta.persistence.Id
    @Column(name = "지점전화", length = 255)
    private String subBranchCodeTelephone;

    @jakarta.persistence.Id
    @Column(name = "FAX", length = 255)
    private String fax;

    @jakarta.persistence.Id
    @Column(name = "아이디", length = 255)
    private String 아이디;

    @jakarta.persistence.Id
    @Column(name = "패스워드", length = 255)
    private String 패스워드;

    @jakarta.persistence.Id
    @Column(name = "인증번호", length = 255)
    private String 인PolicyNumber호;

    @jakarta.persistence.Id
    @Column(name = "비고", length = 255)
    private String remarks;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String storeCode;
        private String storeName;
        private String insuranceCompany;
        private String subBranchCode;
        private String managementSubBranchName;
        private String insuranceCompanySubBranchName;
        private String subBranchCode장Name;
        private String subBranchCode장연락처;
        private String 총무;
        private String subBranchCodeTelephone;
        private String fax;
        private String 아이디;
        private String 패스워드;
        private String 인PolicyNumber호;
        private String remarks;
    }
}