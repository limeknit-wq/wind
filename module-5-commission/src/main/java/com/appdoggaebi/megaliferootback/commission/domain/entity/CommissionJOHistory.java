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
@Table(name = "수수료작업이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommissionJOHistory.Id.class)
public class CommissionJOHistory {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "작업구분", length = 30)
    private String workType;

    @jakarta.persistence.Id
    @Column(name = "작업내용", length = 30)
    private String Content;

    @jakarta.persistence.Id
    @Column(name = "항목구분코드", length = 10)
    private String itemCategoryCode;

    @jakarta.persistence.Id
    @Column(name = "항목코드", length = 10)
    private String itemCode;

    @jakarta.persistence.Id
    @Column(name = "작업시작시간", length = 30)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "작업종료시간", length = 30)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "작업자", length = 10)
    private String worker;

    @jakarta.persistence.Id
    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String insuranceCompanyCode;
        private String workType;
        private String Content;
        private String itemCategoryCode;
        private String itemCode;
        private String colUnnamed;
        private String colUnnamed2;
        private String worker;
        private LocalDateTime systemDate;
    }
}