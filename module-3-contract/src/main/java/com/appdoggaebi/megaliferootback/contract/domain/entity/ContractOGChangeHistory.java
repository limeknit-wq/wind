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
@Table(name = "계약_이관변경이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractOGChangeHistory.Id.class)
public class ContractOGChangeHistory {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "변경기준일자", length = 8)
    private String changeBaseDate;

    @Column(name = "변경구분", length = 2)
    private String changeType;

    @Column(name = "변경전_모집사원코드", length = 10)
    private String change_RecruitEmployeeCode;

    @Column(name = "변경전_관리사원코드", length = 10)
    private String change_ManagerEmployeeCode;

    @Column(name = "변경후_모집사원코드", length = 10)
    private String change_RecruitEmployeeCode2;

    @Column(name = "변경후_관리사원코드", length = 10)
    private String change_ManagerEmployeeCode2;

    @Column(name = "이관구분", length = 10)
    private String Category;

    @Column(name = "이관사유", length = 1000)
    private String colUnnamed;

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
        private String policyNumber;
        private Long serialNumber;
    }
}