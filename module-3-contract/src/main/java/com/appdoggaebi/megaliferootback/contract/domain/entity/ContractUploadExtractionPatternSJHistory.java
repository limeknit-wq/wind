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
@Table(name = "계약_업로드추출패턴_삭제이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractUploadExtractionPatternSJHistory.Id.class)
public class ContractUploadExtractionPatternSJHistory {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 6)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "계약구분", length = 20)
    private String contractType;

    @jakarta.persistence.Id
    @Column(name = "항목명", length = 100)
    private String itemName;

    @jakarta.persistence.Id
    @Column(name = "엑셀항목명", length = 1000)
    private String excelItemName;

    @jakarta.persistence.Id
    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String insuranceCompanyCode;
        private String contractType;
        private String itemName;
        private String excelItemName;
        private String registerEmployeeCode;
        private LocalDateTime registerDate;
    }
}