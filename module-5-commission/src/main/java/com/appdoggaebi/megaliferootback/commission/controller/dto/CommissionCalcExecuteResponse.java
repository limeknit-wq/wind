package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.annotation.JsonInclude;

import java.util.Map;

@JsonInclude(JsonInclude.Include.NON_NULL)
public record CommissionCalcExecuteResponse(
        Boolean result,
        String message,
        Integer detailCount,
        Integer summaryCount,
        Long spElapsedMs,
        Long totalElapsedMs,
        Integer legacyDetailCount,
        Integer legacySummaryCount
) {
    public static CommissionCalcExecuteResponse fromLegacy(Map<String, Object> legacy) {
        return new CommissionCalcExecuteResponse(
                booleanValue(legacy.get("result")),
                stringValue(legacy.get("message")),
                intValue(legacy.get("detailCount")),
                intValue(legacy.get("summaryCount")),
                longValue(legacy.get("spElapsedMs")),
                longValue(legacy.get("totalElapsedMs")),
                intValue(legacy.get("legacyDetailCount")),
                intValue(legacy.get("legacySummaryCount"))
        );
    }

    private static Boolean booleanValue(Object value) {
        if (value instanceof Boolean booleanValue) {
            return booleanValue;
        }
        if (value == null) {
            return null;
        }
        return Boolean.valueOf(value.toString());
    }

    private static String stringValue(Object value) {
        return value == null ? null : value.toString();
    }

    private static Integer intValue(Object value) {
        if (value instanceof Number number) {
            return number.intValue();
        }
        if (value == null) {
            return null;
        }
        return Integer.valueOf(value.toString());
    }

    private static Long longValue(Object value) {
        if (value instanceof Number number) {
            return number.longValue();
        }
        if (value == null) {
            return null;
        }
        return Long.valueOf(value.toString());
    }
}
