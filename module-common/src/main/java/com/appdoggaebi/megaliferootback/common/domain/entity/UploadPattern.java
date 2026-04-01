package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "업로드패턴")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(UploadPattern.Id.class)
public class UploadPattern {

    @jakarta.persistence.Id
    @Column(name = "구분", length = 50)
    private String category;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 15)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "항목명", length = 50)
    private String itemName;

    @Column(name = "엑셀", length = 3)
    private String colUnnamed;

    @Column(name = "추출", length = 3)
    private String extraction;

    @Column(name = "엑셀항목명", length = 50)
    private String excelItemName;

    @Column(name = "작업자", length = 50)
    private String worker;

    @Column(name = "최종작업일")
    private LocalDateTime lastWorkDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String category;
        private String insuranceCompanyCode;
        private String itemName;
    }
}