package com.appdoggaebi.megaliferootback.stats.controller.dto;

import com.fasterxml.jackson.annotation.JsonInclude;

import java.util.List;

@JsonInclude(JsonInclude.Include.NON_NULL)
public record StatsPerformanceSummaryRowResponse(
        String buName,
        String hqName,
        String brName,
        String ctName,
        String tmName,
        String storeName,
        String employeeCode,
        String employeeName,
        Integer headCountTotal,
        Integer headCountActive,
        String activeRate,
        Long lifeCount,
        Long lifeMonthlyPremium,
        Long lifeFirstPremium,
        Long lifeMonthlyInsurance,
        Long lifeWholeLife,
        Long lifeProtection,
        Long lifeCi,
        Long lifeExecutive,
        Long lifeTerm,
        Long lifeAnnuity,
        Long lifeAnnuitySavings,
        Long lifeVariableWholeLife,
        Long lifeVul,
        Long lifeVa,
        Long nonLifeCount,
        Long nonLifeMonthlyPremium,
        Long nonLifeFirstPremium,
        Long nonLifeMonthlyInsurance,
        Long nonLifeProtection,
        Long nonLifeAnnuity,
        Long nonLifeProperty,
        Long nonLifeSavings,
        Long autoCount,
        Long autoPremium,
        Long generalCount,
        Long generalPremium,
        List<StatsMetricCellResponse> metricCells
) {
}
