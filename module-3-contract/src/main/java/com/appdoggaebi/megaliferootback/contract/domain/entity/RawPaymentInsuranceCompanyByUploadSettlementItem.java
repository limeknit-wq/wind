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
@Table(name = "RAW_지급_보험사별_업로드_정산항목")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RawPaymentInsuranceCompanyByUploadSettlementItem.Id.class)
public class RawPaymentInsuranceCompanyByUploadSettlementItem {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 1)
    private String category;

    @jakarta.persistence.Id
    @Column(name = "정산항목", length = 50)
    private String settlementItem;

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Integer seq;

    @Column(name = "테이블명", length = 50)
    private String tableName;

    @Column(name = "파일명", length = 50)
    private String fileName;

    @Column(name = "시트번호", length = 2)
    private String Number;

    @Column(name = "시트명", length = 50)
    private String Name;

    @Column(name = "계약상세정보", length = 50)
    private String contractDetailInfo;

    @Column(name = "업로드횟수")
    private Integer upload;

    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @Column(name = "작업일자", length = 8)
    private String workDate;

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
        private String category;
        private String settlementItem;
        private Integer seq;
    }
}