package com.appdoggaebi.megaliferootback.commission.domain.entity;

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
@Table(name = "수수료추출패턴")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommissionExtractionPattern.Id.class)
public class CommissionExtractionPattern {

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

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
    private String colUnnamed;

    @Column(name = "수수료", length = 3)
    private String commission;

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
        private String headquartersCode;
        private String itemName;
        private String companyCode;
        private String employeeCode;
    }
}