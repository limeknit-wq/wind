package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_고액계약미유지")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskGOContractMMaintenance.Id.class)
public class RiskGOContractMMaintenance {

    @jakarta.persistence.Id
    @Column(name = "기준년월", length = 6)
    private String baseMonth;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 30)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "관련사원코드", length = 10)
    private String relatedEmployeeCode;

    @Column(name = "진행상태", length = 10)
    private String progressStatus;

    @Column(name = "관심계약여부", length = 10)
    private String ContractYn;

    @Column(name = "인사유의자여부", length = 10)
    private String Yn;

    @Column(name = "자동추출결과", length = 10)
    private String ExtractionResult;

    @Column(name = "자기계약여부", length = 10)
    private String ContractYn2;

    @Column(name = "시점계약상태", length = 10)
    private String ContractStatus;

    @Column(name = "소멸년월", length = 6)
    private String colUnnamed;

    @Column(name = "패널티")
    private Long colUnnamed2;

    @Column(name = "RMS등급", length = 10)
    private String rMSGrade;

    @Column(name = "사유서파일명", length = 100)
    private String FileName;

    @Column(name = "사유서경로", length = 100)
    private String colUnnamed3;

    @Column(name = "전전월미유지여부", length = 10)
    private String twoMonthsAgoPreviousMonthMaintenanceYn;

    @Column(name = "전월미유지여부", length = 10)
    private String previousMonthMaintenanceYn;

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
        private String baseMonth;
        private String insuranceCompanyCode;
        private String policyNumber;
        private String relatedEmployeeCode;
    }
}