package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.annotation.JsonProperty;

import java.math.BigDecimal;
import java.util.Map;

public record EmployeePayRateGradeResponse(
        @JsonProperty("등급")
        Integer grade,

        @JsonProperty("등급명")
        String gradeName,

        @JsonProperty("등급구분")
        String gradeType,

        @JsonProperty("지급기준")
        String paymentBasis,

        @JsonProperty("지급율")
        BigDecimal paymentRate
) {
    public static EmployeePayRateGradeResponse fromLegacyRow(Map<String, Object> row) {
        return new EmployeePayRateGradeResponse(
                requiredInteger(row, "등급"),
                requiredString(row, "등급명"),
                requiredString(row, "등급구분"),
                requiredString(row, "지급기준"),
                requiredBigDecimal(row, "지급율")
        );
    }

    private static Integer requiredInteger(Map<String, Object> row, String field) {
        Object value = required(row, field);
        if (value instanceof Number number) {
            return number.intValue();
        }
        try {
            return Integer.valueOf(value.toString());
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Invalid employee pay-rate grade integer field: " + field, e);
        }
    }

    private static String requiredString(Map<String, Object> row, String field) {
        return required(row, field).toString();
    }

    private static BigDecimal requiredBigDecimal(Map<String, Object> row, String field) {
        Object value = required(row, field);
        if (value instanceof BigDecimal decimal) {
            return decimal;
        }
        if (value instanceof Number number) {
            return new BigDecimal(number.toString());
        }
        try {
            return new BigDecimal(value.toString());
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Invalid employee pay-rate grade decimal field: " + field, e);
        }
    }

    private static Object required(Map<String, Object> row, String field) {
        if (!row.containsKey(field) || row.get(field) == null) {
            throw new IllegalArgumentException("Missing employee pay-rate grade field: " + field);
        }
        return row.get(field);
    }
}
