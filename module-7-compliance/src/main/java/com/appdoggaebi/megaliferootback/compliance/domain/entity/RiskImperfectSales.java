package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_불완전판매")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskImperfectSales.Id.class)
public class RiskImperfectSales {

    @jakarta.persistence.Id
    @Column(name = "접수번호")
    private Integer Number;

    @jakarta.persistence.Id
    @Column(name = "처리일자", length = 8)
    private String processDate;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "관련사원코드", length = 8)
    private String relatedEmployeeCode;

    @Column(name = "불판사유코드", length = 10)
    private String Code;

    @Column(name = "비매칭확정", length = 1)
    private String colUnnamed;

    @Column(name = "비고", length = 200)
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
        private Integer Number;
        private String processDate;
        private String insuranceCompanyCode;
        private String policyNumber;
    }
}