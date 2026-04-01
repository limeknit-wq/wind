package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_마감관리_지사수수료_정산마감")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyClosingManagementBranchCommissionSettlementClosing.Id.class)
public class SyClosingManagementBranchCommissionSettlementClosing {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "지급년월", length = 6)
    private String payment;

    @Column(name = "마감구분", length = 10)
    private String closingType;

    @Column(name = "건별마감", length = 1)
    private String perCaseClosing;

    @Column(name = "건별마감_비고", length = 500)
    private String perCaseClosing_Remarks;

    @Column(name = "수수료정산", length = 1)
    private String commissionSettlement;

    @Column(name = "수수료정산_지사오픈", length = 1)
    private String commissionSettlement_BranchCode;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String insuranceCompanyCode;
        private LocalDateTime registerDate;
    }
}