package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_월말월초집중계약")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskOMOChJJContract.Id.class)
public class RiskOMOChJJContract {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "보종코드", length = 20)
    private String insuranceTypeCode;

    @Column(name = "신계약건수")
    private Integer newContractCount;

    @Column(name = "신계약보험료")
    private Long newContractPremium;

    @Column(name = "건수비율", precision = 6, scale = 1)
    private BigDecimal countRate;

    @Column(name = "보험료비율", precision = 6, scale = 1)
    private BigDecimal premiumRate;

    @Column(name = "생보건수")
    private Integer Count;

    @Column(name = "생보보험료")
    private Long Premium;

    @Column(name = "손보건수")
    private Integer Count2;

    @Column(name = "손보보험료")
    private Long Premium2;

    @Column(name = "총건수")
    private Integer Count3;

    @Column(name = "총보험료")
    private Long Premium3;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
        private String employeeCode;
        private String insuranceCompanyCode;
        private String insuranceTypeCode;
    }
}