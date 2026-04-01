package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "RMS_산출결과")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RmsSChResult.Id.class)
public class RmsSChResult {

    @jakarta.persistence.Id
    @Column(name = "적용월", length = 6)
    private String applyMonth;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 9)
    private String employeeCode;

    @Column(name = "사원명", length = 50)
    private String employeeName;

    @Column(name = "정기_종신")
    private Long termWholeLife;

    @Column(name = "생손보계")
    private Long lifeNonLifeTotal;

    @Column(name = "기초리스크")
    private Long baseRisk;

    @Column(name = "연체율", precision = 18, scale = 1)
    private BigDecimal overdueRate;

    @Column(name = "연체가중치", precision = 18, scale = 1)
    private BigDecimal overdue;

    @Column(name = "미유지합계")
    private Long nonMaintenanceTotal;

    @Column(name = "미유지율가중치", precision = 18, scale = 1)
    private BigDecimal nonMaintenanceRateWeight;

    @Column(name = "말일자비중", precision = 18, scale = 1)
    private BigDecimal endDateRatio;

    @Column(name = "말일자가중치", precision = 18, scale = 1)
    private BigDecimal endDateWeight;

    @Column(name = "근속월수")
    private Long tenureMonths;

    @Column(name = "근속월가중치", precision = 18, scale = 1)
    private BigDecimal tenureMonthWeight;

    @Column(name = "리스크총액")
    private Long riskTotal;

    @Column(name = "보증금액")
    private Long guaranteeAmount;

    @Column(name = "잔존리스크")
    private Long residualRisk;

    @Column(name = "평가등급", length = 20)
    private String evaluationGrade;

    @Column(name = "전월집중관리여부", length = 1)
    private String previousMonthManagementYn;

    @Column(name = "등록자", length = 20)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String applyMonth;
        private String employeeCode;
    }
}
