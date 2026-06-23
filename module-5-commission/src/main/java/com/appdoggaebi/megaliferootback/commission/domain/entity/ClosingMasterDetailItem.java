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
@Table(name = "마감마스터_상세항목")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ClosingMasterDetailItem.Id.class)
public class ClosingMasterDetailItem {

    @jakarta.persistence.Id
    @Column(name = "항목아이디")
    private Integer item;

    @jakarta.persistence.Id
    @Column(name = "업적년월")
    private Integer performanceMonth;

    @Column(name = "마감아이디")
    private Integer closingId;

    @Column(name = "마감항목", length = 10)
    private String closingItem;

    @Column(name = "마감항목코드", length = 10)
    private String closingItemCode;

    @Column(name = "마감여부", length = 1)
    private String closingYn;

    @Column(name = "마감기준일자", length = 8)
    private String closingBaseDate;

    @Column(name = "비고", length = 100)
    private String remarks;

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
        private Integer item;
        private Integer performanceMonth;
    }
}