package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_제재이력테이블")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskSanctionHistoryTOB.Id.class)
public class RiskSanctionHistoryTOB {

    @jakarta.persistence.Id
    @Column(name = "접수일자", length = 8)
    private String receptionDate;

    @jakarta.persistence.Id
    @Column(name = "제재FP사원코드", length = 10)
    private String sanctionFPEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "제재FP소속코드", length = 10)
    private String sanctionFPCode;

    @Column(name = "제재FP사원명", length = 30)
    private String sanctionFPEmployeeName;

    @Column(name = "제재사유", length = 100)
    private String sanction;

    @Column(name = "처리결과", length = 100)
    private String processingResult;

    @Column(name = "영업정지시작일자", length = 8)
    private String StartDate;

    @Column(name = "영업정지종료일자", length = 8)
    private String EndDate;

    @Column(name = "비고", length = 50)
    private String remarks;

    @Column(name = "금융사고유무", length = 1)
    private String colUnnamed;

    @Column(name = "사고명", length = 200)
    private String Name;

    @Column(name = "사고발생일", length = 8)
    private String colUnnamed2;

    @Column(name = "사고종료일", length = 8)
    private String colUnnamed3;

    @Column(name = "제재명", length = 200)
    private String sanctionName;

    @Column(name = "제재일", length = 8)
    private String sanction2;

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
        private String receptionDate;
        private String sanctionFPEmployeeCode;
        private Long serialNumber;
    }
}