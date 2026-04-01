package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_사용인코드_사업단")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeAgentCodeBusinessD.Id.class)
public class EmployeeAgentCodeBusinessD {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "사용인코드", length = 30)
    private String agentCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "본사_일련번호")
    private Long serialNumberAlt;

    @Column(name = "시작일자", length = 8)
    private String startDate;

    @Column(name = "종료일자", length = 8)
    private String endDate;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "정산점포코드", length = 10)
    private String settlementStoreCode;

    @Column(name = "위촉일자", length = 8)
    private String commissionDate;

    @Column(name = "해촉일자", length = 8)
    private String dismissalDate;

    @Column(name = "대표코드여부", length = 1)
    private String representativeCodeYn;

    @Column(name = "손보협회등록일", length = 8)
    private String nonLifeAssociationRegistrationDate;

    @Column(name = "손보제3등록일", length = 8)
    private String nonLifeThirdRegistrationDate;

    @Column(name = "재적산출제외대상여부", length = 1)
    private String enrollmentExclusionYn;

    @Column(name = "업로드_등록일자", length = 8)
    private String uploadRegistrationDate;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "원수사비밀번호", length = 50)
    private String insurerPassword;

    @Column(name = "본사등록여부", length = 2)
    private String RegistrationYn;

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
        private String insuranceCompanyCode;
        private String agentCode;
        private Long serialNumber;
    }
}