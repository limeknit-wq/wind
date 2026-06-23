package com.appdoggaebi.megaliferootback.commission.domain.entity;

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
@Table(name = "마감마스터_상세항목이력_HIS")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class ClosingMasterDetailItemHistory {

    @Id
    @Column(name = "이력아이디")
    private Integer history;

    @Column(name = "항목아이디")
    private Integer item;

    @Column(name = "마감여부", length = 1)
    private String closingYn;

    @Column(name = "마감기준일자", length = 8)
    private String closingBaseDate;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

}