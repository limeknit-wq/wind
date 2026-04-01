package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_자동차수수료지급율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsAutoCommissionPaymentRate.Id.class)
public class IsAutoCommissionPaymentRate {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "시작년월", length = 6)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "종료년월", length = 6)
    private String colUnnamed2;

    @Column(name = "일련번호")
    private Integer serialNumber;

    @Column(name = "비사업용성과율_일반", precision = 6, scale = 4)
    private BigDecimal businessPerformanceRateAlt;

    @Column(name = "비사업용성과율_공동", precision = 6, scale = 4)
    private BigDecimal businessPerformanceRate2Alt;

    @Column(name = "사업용성과율_일반", precision = 6, scale = 4)
    private BigDecimal businessPerformanceRate;

    @Column(name = "사업용성과율_공동", precision = 6, scale = 4)
    private BigDecimal businessPerformanceRate2;

    @Column(name = "비고", length = 300)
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
        private String insuranceCompanyCode;
        private String colUnnamed;
        private String colUnnamed2;
    }
}