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
@Table(name = "마감마스터_입사신청서")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class ClosingMasterJoinApplication {

    @Id
    @Column(name = "마감구분", length = 50)
    private String closingType;

    @Column(name = "마감여부", length = 1)
    private String closingYn;

    @Column(name = "비고", length = 300)
    private String remarks;

    @Column(name = "마감처리_사원코드", length = 10)
    private String closingProcessing_EmployeeCode;

    @Column(name = "마감처리_일자")
    private LocalDateTime closingProcessing_DateValue;

    @Column(name = "마감전처리_사원코드", length = 10)
    private String closingProcessing_EmployeeCode2;

    @Column(name = "마감전처리_일자")
    private LocalDateTime closingProcessing_DateValue2;

}