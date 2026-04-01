package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "RISK_제재심의대상자")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskSanctionReviewDSJ.Id.class)
public class RiskSanctionReviewDSJ {

    @jakarta.persistence.Id
    @Column(name = "대상자일련번호")
    private Integer SerialNumber;

    @jakarta.persistence.Id
    @Column(name = "심의위일련번호")
    private Integer reviewSerialNumber;

    @Column(name = "대상사원코드", length = 10)
    private String EmployeeCode;

    @Column(name = "진행상태", length = 2)
    private String progressStatus;

    @Column(name = "대상등록일", length = 8)
    private String Registration;

    @Column(name = "선정사유", length = 2)
    private String colUnnamed;

    @Column(name = "해당제제명", length = 2)
    private String Name;

    @Column(name = "과태료부과", length = 1)
    private String colUnnamed2;

    @Column(name = "유효제재이력", length = 1)
    private String SanctionHistory;

    @Column(name = "소명서파일명", length = 100)
    private String NameFileName;

    @Column(name = "소명서파일경로", length = 200)
    private String NameFilePath;

    @Column(name = "결과제재명", length = 2)
    private String resultSanctionName;

    @Column(name = "수령확인")
    private LocalDateTime colUnnamed3;

    @Column(name = "상벌사항등록", length = 1)
    private String rewardPenaltyMatterRegistration;

    @Column(name = "지점의견", length = 100)
    private String subBranchCode;

    @Column(name = "사업단의견", length = 100)
    private String businessUnitCode;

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
        private Integer SerialNumber;
        private Integer reviewSerialNumber;
    }
}