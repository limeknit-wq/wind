package com.appdoggaebi.megaliferootback.stats.controller.dto;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

public final class StatsPerformanceSummaryRowMapper {

    private static final Set<String> FIXED_FIELDS = new LinkedHashSet<>(List.of(
            "buName",
            "hqName",
            "brName",
            "ctName",
            "tmName",
            "storeName",
            "employeeCode",
            "employeeName",
            "headCountTotal",
            "headCountActive",
            "activeRate",
            "lifeCount",
            "lifeMonthlyPremium",
            "lifeFirstPremium",
            "lifeMonthlyInsurance",
            "lifeWholeLife",
            "lifeProtection",
            "lifeCi",
            "lifeExecutive",
            "lifeTerm",
            "lifeAnnuity",
            "lifeAnnuitySavings",
            "lifeVariableWholeLife",
            "lifeVul",
            "lifeVa",
            "nonLifeCount",
            "nonLifeMonthlyPremium",
            "nonLifeFirstPremium",
            "nonLifeMonthlyInsurance",
            "nonLifeProtection",
            "nonLifeAnnuity",
            "nonLifeProperty",
            "nonLifeSavings",
            "autoCount",
            "autoPremium",
            "generalCount",
            "generalPremium"
    ));

    private StatsPerformanceSummaryRowMapper() {
    }

    public static StatsPerformanceSummaryRowResponse fromLegacyRow(Map<String, Object> row) {
        return new StatsPerformanceSummaryRowResponse(
                requiredString(row, "buName"),
                requiredString(row, "hqName"),
                requiredString(row, "brName"),
                requiredString(row, "ctName"),
                requiredString(row, "tmName"),
                requiredString(row, "storeName"),
                optionalString(row, "employeeCode"),
                optionalString(row, "employeeName"),
                requiredInteger(row, "headCountTotal"),
                requiredInteger(row, "headCountActive"),
                requiredString(row, "activeRate"),
                requiredLong(row, "lifeCount"),
                requiredLong(row, "lifeMonthlyPremium"),
                requiredLong(row, "lifeFirstPremium"),
                requiredLong(row, "lifeMonthlyInsurance"),
                requiredLong(row, "lifeWholeLife"),
                requiredLong(row, "lifeProtection"),
                requiredLong(row, "lifeCi"),
                requiredLong(row, "lifeExecutive"),
                requiredLong(row, "lifeTerm"),
                requiredLong(row, "lifeAnnuity"),
                requiredLong(row, "lifeAnnuitySavings"),
                requiredLong(row, "lifeVariableWholeLife"),
                requiredLong(row, "lifeVul"),
                requiredLong(row, "lifeVa"),
                requiredLong(row, "nonLifeCount"),
                requiredLong(row, "nonLifeMonthlyPremium"),
                requiredLong(row, "nonLifeFirstPremium"),
                requiredLong(row, "nonLifeMonthlyInsurance"),
                requiredLong(row, "nonLifeProtection"),
                requiredLong(row, "nonLifeAnnuity"),
                requiredLong(row, "nonLifeProperty"),
                requiredLong(row, "nonLifeSavings"),
                requiredLong(row, "autoCount"),
                requiredLong(row, "autoPremium"),
                requiredLong(row, "generalCount"),
                requiredLong(row, "generalPremium"),
                metricCells(row)
        );
    }

    private static List<StatsMetricCellResponse> metricCells(Map<String, Object> row) {
        List<StatsMetricCellResponse> cells = new ArrayList<>();
        int order = 0;
        for (Map.Entry<String, Object> entry : row.entrySet()) {
            if (FIXED_FIELDS.contains(entry.getKey()) || entry.getValue() == null) {
                continue;
            }
            cells.add(new StatsMetricCellResponse(
                    entry.getKey(),
                    entry.getKey(),
                    toBigDecimal(entry.getValue(), entry.getKey()),
                    "amount",
                    order++
            ));
        }
        return List.copyOf(cells);
    }

    private static String requiredString(Map<String, Object> row, String field) {
        Object value = required(row, field);
        return value.toString();
    }

    private static String optionalString(Map<String, Object> row, String field) {
        Object value = row.get(field);
        return value == null ? null : value.toString();
    }

    private static Integer requiredInteger(Map<String, Object> row, String field) {
        Object value = required(row, field);
        if (value instanceof Number number) {
            return number.intValue();
        }
        return Integer.valueOf(value.toString());
    }

    private static Long requiredLong(Map<String, Object> row, String field) {
        Object value = required(row, field);
        if (value instanceof Number number) {
            return number.longValue();
        }
        return Long.valueOf(value.toString());
    }

    private static BigDecimal toBigDecimal(Object value, String field) {
        if (value instanceof BigDecimal decimal) {
            return decimal;
        }
        if (value instanceof Number number) {
            return new BigDecimal(number.toString());
        }
        try {
            return new BigDecimal(value.toString());
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Invalid performance summary metric value: " + field, e);
        }
    }

    private static Object required(Map<String, Object> row, String field) {
        if (!row.containsKey(field) || row.get(field) == null) {
            throw new IllegalArgumentException("Missing performance summary field: " + field);
        }
        return row.get(field);
    }
}
