package com.appdoggaebi.megaliferootback.commission.domain.entity;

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
import java.math.BigDecimal;

@Entity
@Table(name = "Pay_한화생명_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayHanwhaLifeBaseData.Id.class)
public class PayHanwhaLifeBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "생산성PDB1204이전율", precision = 18, scale = 4)
    private BigDecimal productivityPdbBefore1204Rate;

    @Column(name = "생산성PDB율", precision = 18, scale = 4)
    private BigDecimal productivityPdbRate;

    @Column(name = "유지PB1율", precision = 18, scale = 4)
    private BigDecimal maintenancePb1Rate;

    @Column(name = "유지PB2율", precision = 18, scale = 4)
    private BigDecimal maintenancePb2Rate;

    @Column(name = "등급GB율", precision = 18, scale = 4)
    private BigDecimal gradeGbRate;

    @Column(name = "생산성PDB가삭감율", precision = 18, scale = 4)
    private BigDecimal productivityPdbDeductionRate;

    @Column(name = "보장실적우대율", precision = 18, scale = 4)
    private BigDecimal guaranteePerformancePreferredRate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}