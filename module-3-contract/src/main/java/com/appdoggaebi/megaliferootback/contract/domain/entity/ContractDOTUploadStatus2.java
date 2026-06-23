package com.appdoggaebi.megaliferootback.contract.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.time.LocalDateTime;

@Entity
@Table(name = "계약데이터업로드현황")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class ContractDOTUploadStatus2 {

    @Id
    @Column(name = "보험사코드", length = 50)
    private String insuranceCompanyCode;

    @Column(name = "수금반영일자", length = 10)
    private String DateValue;

    @Column(name = "보유반영기준월", length = 10)
    private String retentionStandard;

    @Column(name = "보유업로드일자", length = 10)
    private String retentionUploadDateValue;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "수정자", length = 15)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

}