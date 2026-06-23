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

@Entity
@Table(name = "RAW2_KB손보_성과")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2KbNonLifePerformance.Id.class)
public class Raw2KbNonLifePerformance {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "사용인", length = 50)
    private String agent;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 50)
    private String category;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "월납회차")
    private Long Installment;

    @jakarta.persistence.Id
    @Column(name = "납방", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "입금보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "수정보험료")
    private Long modifiedPremium;

    @jakarta.persistence.Id
    @Column(name = "보종코드", length = 50)
    private String insuranceTypeCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "계약구분", length = 50)
    private String contractType;

    @jakarta.persistence.Id
    @Column(name = "장기성과수수료")
    private Long PerformanceCommission;

    @jakarta.persistence.Id
    @Column(name = "유지관리수수료")
    private Long maintenanceManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "수금수수료")
    private Long collectionCommission;

    @jakarta.persistence.Id
    @Column(name = "장기성과환수부활수수료")
    private Long PerformanceRefundRevivalCommission;

    @jakarta.persistence.Id
    @Column(name = "임시1", length = 50)
    private String temp1;

    @jakarta.persistence.Id
    @Column(name = "임시2", length = 50)
    private String temp2;

    @jakarta.persistence.Id
    @Column(name = "임시3", length = 50)
    private String temp3;

    @jakarta.persistence.Id
    @Column(name = "임시4", length = 50)
    private String temp4;

    @jakarta.persistence.Id
    @Column(name = "임시5", length = 50)
    private String temp5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String agent;
        private String category;
        private String contractDate;
        private String contractorName;
        private Long Installment;
        private String colUnnamed;
        private Long Premium;
        private Long modifiedPremium;
        private String insuranceTypeCode;
        private String productName;
        private String contractType;
        private Long PerformanceCommission;
        private Long maintenanceManagementCommission;
        private Long collectionCommission;
        private Long PerformanceRefundRevivalCommission;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}