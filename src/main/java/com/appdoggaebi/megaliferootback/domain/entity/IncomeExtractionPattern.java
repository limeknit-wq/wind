package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "수입추출패턴")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IncomeExtractionPattern.Id.class)
public class IncomeExtractionPattern {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 20)
    private String insuranceCompanyCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "보험사코드", insertable = false, updatable = false)
    private InsuranceCompanyCode insuranceCompany;

    @jakarta.persistence.Id
    @Column(name = "테이블명", length = 80)
    private String tableName;

    @jakarta.persistence.Id
    @Column(name = "항목명", length = 80)
    private String itemName;

    @jakarta.persistence.Id
    @Column(name = "회사코드", length = 20)
    private String companyCode;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 20)
    private String employeeCode;

    @Column(name = "엑셀", length = 3)
    private String excel;

    @Column(name = "수입", length = 3)
    private String income;

    @Column(name = "엑셀항목명", length = 80)
    private String excelItemName;

    @Column(name = "작업자", length = 50)
    private String worker;

    @Column(name = "최종작업일")
    private LocalDateTime lastWorkDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String insuranceCompanyCode;
        private String tableName;
        private String itemName;
        private String companyCode;
        private String employeeCode;
    }
}
