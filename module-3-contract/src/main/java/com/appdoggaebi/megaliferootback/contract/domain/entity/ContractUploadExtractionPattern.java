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
@Table(name = "계약_업로드추출패턴")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractUploadExtractionPattern.Id.class)
public class ContractUploadExtractionPattern {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 15)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "업로드구분", length = 30)
    private String uploadCategory;

    @jakarta.persistence.Id
    @Column(name = "계약구분", length = 10)
    private String contractType;

    @jakarta.persistence.Id
    @Column(name = "상세구분", length = 10)
    private String detailType;

    @jakarta.persistence.Id
    @Column(name = "항목명", length = 100)
    private String itemName;

    @Column(name = "위치", length = 100)
    private String colUnnamed;

    @Column(name = "엑셀위치", length = 100)
    private String excelPosition;

    @Column(name = "엑셀항목명", length = 1000)
    private String excelItemName;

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
        private String uploadCategory;
        private String contractType;
        private String detailType;
        private String itemName;
    }
}