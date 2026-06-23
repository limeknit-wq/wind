package com.appdoggaebi.megaliferootback.contract.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.IdClass;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "RAW_보험사별_수입_추출패턴")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IncomeExtractionPattern.Id.class)
public class IncomeExtractionPattern {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "테이블명", length = 50)
    private String tableName;

    @jakarta.persistence.Id
    @Column(name = "항목명", length = 100)
    private String itemName;

    @Column(name = "수입위치", length = 3)
    private String incomePosition;

    @Column(name = "엑셀위치", length = 3)
    private String excelPosition;

    @Column(name = "엑셀항목명", length = 80)
    private String excelItemName;

    @Column(name = "등록사원코드", length = 50)
    private String registerEmployeeCode;

    @Column(name = "최종작업일")
    private LocalDateTime lastWorkDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String insuranceCompanyCode;
        private String tableName;
        private String itemName;
    }
}