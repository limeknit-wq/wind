package com.appdoggaebi.megaliferootback.commission.controller.dto;

import java.util.Map;
import java.util.Objects;

public record CommissionSichaekOrgSummaryRowResponse(
        String performanceMonth,
        String employeeCode,
        String employeeName,
        String employmentStatus,
        Long count,
        Long premiumSum,
        Long convertedPremiumSum,
        Long paidCommissionSum,
        Long buCommissionSum,
        Long branchCommissionSum,
        Long subBranchCommissionSum,
        Long teamCommissionSum
) {
    public static CommissionSichaekOrgSummaryRowResponse fromLegacyRow(Map<String, Object> row) {
        Objects.requireNonNull(row, "row");
        return new CommissionSichaekOrgSummaryRowResponse(
                stringValue(row.get("performanceMonth")),
                stringValue(row.get("employeeCode")),
                stringValue(row.get("employeeName")),
                stringValue(row.get("employmentStatus")),
                longValue(row.get("count")),
                longValue(row.get("premiumSum")),
                longValue(row.get("convertedPremiumSum")),
                longValue(row.get("paidCommissionSum")),
                longValue(row.get("buCommissionSum")),
                longValue(row.get("branchCommissionSum")),
                longValue(row.get("subBranchCommissionSum")),
                longValue(row.get("teamCommissionSum"))
        );
    }

    private static String stringValue(Object value) {
        return value == null ? null : value.toString();
    }

    private static Long longValue(Object value) {
        if (value instanceof Number number) {
            return number.longValue();
        }
        if (value == null || value.toString().isBlank()) {
            return null;
        }
        return Long.valueOf(value.toString());
    }
}
