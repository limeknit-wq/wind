package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "리스크_동일계약자_통계")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskDOContractJStatistics.Id.class)
public class RiskDOContractJStatistics {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "기준년월", length = 6)
    private String baseMonth;

    @Column(name = "구분", length = 1)
    private String category;

    @Column(name = "직상점포코드", length = 10)
    private String directStoreCode;

    @Column(name = "수금지점코드", length = 10)
    private String collectionSubBranchCode;

    @Column(name = "수금사원코드", length = 10)
    private String collectionEmployeeCode;

    @Column(name = "계약자명", length = 80)
    private String contractorName;

    @Column(name = "동일계약자수")
    private Integer Contractor;

    @Column(name = "동일계약건수")
    private Integer ContractCount;

    @Column(name = "정상")
    private Integer colUnnamed;

    @Column(name = "실효")
    private Integer colUnnamed2;

    @Column(name = "해약")
    private Integer colUnnamed3;

    @Column(name = "해지")
    private Integer colUnnamed4;

    @Column(name = "반송")
    private Integer colUnnamed5;

    @Column(name = "청약철회")
    private Integer colUnnamed6;

    @Column(name = "진행상태", length = 10)
    private String progressStatus;

    @Column(name = "인사유의자여부", length = 10)
    private String Yn;

    @Column(name = "사유등록", length = 100)
    private String Registration;

    @Column(name = "전전월해당유무", length = 1)
    private String PreviousMonth;

    @Column(name = "직전월해당유무", length = 1)
    private String PreviousMonth2;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long serialNumber;
        private String baseMonth;
    }
}