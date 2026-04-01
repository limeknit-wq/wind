package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_미유지상세")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskMMaintenanceDetail.Id.class)
public class RiskMMaintenanceDetail {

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
    @Column(name = "모집년월", length = 6)
    private String colUnnamed;

    @Column(name = "보종코드", length = 30)
    private String insuranceTypeCode;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @Column(name = "최종납입월도", length = 6)
    private String lastPaymentMonth;

    @Column(name = "최종납입회차", length = 10)
    private String lastPaymentInstallment;

    @Column(name = "수금사원코드", length = 10)
    private String collectionEmployeeCode;

    @Column(name = "수금_직상점포", length = 10)
    private String DirectStore;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String baseMonth;
        private String insuranceCompanyCode;
        private String policyNumber;
        private String colUnnamed;
    }
}