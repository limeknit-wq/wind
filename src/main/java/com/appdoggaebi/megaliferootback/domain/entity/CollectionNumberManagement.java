package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "증번관리")
@IdClass(CollectionNumberManagement.Id.class)
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class CollectionNumberManagement {

    @jakarta.persistence.Id
    @Column(name = "마감일자", length = 10)
    private String closingDate;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 20)
    private String insuranceCompanyCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "보험사코드", insertable = false, updatable = false)
    private InsuranceCompanyCode insuranceCompany;

    @jakarta.persistence.Id
    @Column(name = "증권번호", columnDefinition = "char(18)")
    private String policyNumber;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "본부코드")
    private Headquarters headquarters;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "지사코드")
    private Branch branch;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "지점코드")
    private SubBranch subBranch;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "사원코드")
    private Employee employee;

    @Column(name = "사원명", length = 50)
    private String employeeName;

    @Column(name = "연결사번", length = 20)
    private String linkedEmployeeNumber;

    @Column(name = "등록자", length = 9)
    private String registrar;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closingDate;
        private String insuranceCompanyCode;
        private String policyNumber;
    }
}
