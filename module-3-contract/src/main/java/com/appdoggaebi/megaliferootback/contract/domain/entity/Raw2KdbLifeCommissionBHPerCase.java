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
@Table(name = "RAW2_KDB생명_수수료부활건별")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2KdbLifeCommissionBHPerCase.Id.class)
public class Raw2KdbLifeCommissionBHPerCase {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "계약번호", length = 50)
    private String contractNumber;

    @jakarta.persistence.Id
    @Column(name = "모집설계사", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "유지회차")
    private Long maintenanceInstallment;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "부활환산월초성적")
    private Long conversionAlt;

    @jakarta.persistence.Id
    @Column(name = "환산월초성적")
    private Long conversion;

    @jakarta.persistence.Id
    @Column(name = "조정부활환산월초성적")
    private Long Conversion2;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "성과수수료")
    private Long performanceCommission;

    @jakarta.persistence.Id
    @Column(name = "보장성판매수수료")
    private Long SalesCommission;

    @jakarta.persistence.Id
    @Column(name = "계약관리수수료")
    private Long contractManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "고성과지원수수료", length = 50)
    private String performanceCommissionAlt;

    @jakarta.persistence.Id
    @Column(name = "파트너쉽수수료")
    private Long Commission;

    @jakarta.persistence.Id
    @Column(name = "유지성과수수료")
    private Long maintenancePerformanceCommission;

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
        private String contractNumber;
        private String colUnnamed;
        private Long maintenanceInstallment;
        private String contractDate;
        private Long conversionAlt;
        private Long conversion;
        private Long Conversion2;
        private String productCode;
        private Long performanceCommission;
        private Long SalesCommission;
        private Long contractManagementCommission;
        private String performanceCommissionAlt;
        private Long Commission;
        private Long maintenancePerformanceCommission;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}