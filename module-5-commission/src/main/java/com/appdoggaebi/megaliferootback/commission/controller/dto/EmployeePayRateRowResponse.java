package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.annotation.JsonProperty;

import java.math.BigDecimal;
import java.util.Map;

public record EmployeePayRateRowResponse(
        @JsonProperty("사원명")
        String employeeName,
        @JsonProperty("사원코드")
        String employeeCode,
        @JsonProperty("직책코드")
        String positionCode,
        @JsonProperty("직책명")
        String positionName,
        @JsonProperty("재직구분")
        String resignedStatus,
        @JsonProperty("수수료등급")
        Integer commissionGrade,
        @JsonProperty("수수료등급명")
        String commissionGradeName,
        @JsonProperty("수수료지급율")
        BigDecimal commissionPaymentRate,
        @JsonProperty("수수료지급기준")
        String commissionPaymentBasis,
        @JsonProperty("유지등급")
        Integer maintenanceGrade,
        @JsonProperty("유지등급명")
        String maintenanceGradeName,
        @JsonProperty("유지지급율")
        BigDecimal maintenancePaymentRate,
        @JsonProperty("유지지급기준")
        String maintenancePaymentBasis,
        @JsonProperty("손보등급")
        Integer nonlifeGrade,
        @JsonProperty("손보등급명")
        String nonlifeGradeName,
        @JsonProperty("손보지급율")
        BigDecimal nonlifePaymentRate,
        @JsonProperty("손보지급기준")
        String nonlifePaymentBasis,
        @JsonProperty("손보유지등급")
        Integer nonlifeMaintenanceGrade,
        @JsonProperty("손보유지등급명")
        String nonlifeMaintenanceGradeName,
        @JsonProperty("손보유지지급율")
        BigDecimal nonlifeMaintenancePaymentRate,
        @JsonProperty("손보유지지급기준")
        String nonlifeMaintenancePaymentBasis,
        @JsonProperty("자동차등급")
        Integer autoGrade,
        @JsonProperty("자동차등급명")
        String autoGradeName,
        @JsonProperty("자동차지급율")
        BigDecimal autoPaymentRate,
        @JsonProperty("자동차지급기준")
        String autoPaymentBasis,
        @JsonProperty("일반등급")
        Integer generalGrade,
        @JsonProperty("일반등급명")
        String generalGradeName,
        @JsonProperty("일반지급율")
        BigDecimal generalPaymentRate,
        @JsonProperty("일반지급기준")
        String generalPaymentBasis,
        @JsonProperty("적립등급")
        Integer reserveGrade,
        @JsonProperty("적립등급명")
        String reserveGradeName,
        @JsonProperty("적립율")
        BigDecimal reserveRate,
        @JsonProperty("적립기준")
        String reserveBasis
) {
    public static EmployeePayRateRowResponse fromLegacyRow(Map<String, Object> row) {
        return new EmployeePayRateRowResponse(
                optionalString(row, "사원명"),
                optionalString(row, "사원코드"),
                optionalString(row, "직책코드"),
                optionalString(row, "직책명"),
                optionalString(row, "재직구분"),
                optionalInteger(row, "수수료등급"),
                optionalString(row, "수수료등급명"),
                optionalBigDecimal(row, "수수료지급율"),
                optionalString(row, "수수료지급기준"),
                optionalInteger(row, "유지등급"),
                optionalString(row, "유지등급명"),
                optionalBigDecimal(row, "유지지급율"),
                optionalString(row, "유지지급기준"),
                optionalInteger(row, "손보등급"),
                optionalString(row, "손보등급명"),
                optionalBigDecimal(row, "손보지급율"),
                optionalString(row, "손보지급기준"),
                optionalInteger(row, "손보유지등급"),
                optionalString(row, "손보유지등급명"),
                optionalBigDecimal(row, "손보유지지급율"),
                optionalString(row, "손보유지지급기준"),
                optionalInteger(row, "자동차등급"),
                optionalString(row, "자동차등급명"),
                optionalBigDecimal(row, "자동차지급율"),
                optionalString(row, "자동차지급기준"),
                optionalInteger(row, "일반등급"),
                optionalString(row, "일반등급명"),
                optionalBigDecimal(row, "일반지급율"),
                optionalString(row, "일반지급기준"),
                optionalInteger(row, "적립등급"),
                optionalString(row, "적립등급명"),
                optionalBigDecimal(row, "적립율"),
                optionalString(row, "적립기준")
        );
    }

    private static String optionalString(Map<String, Object> row, String field) {
        Object value = requiredKey(row, field);
        return value != null ? value.toString() : null;
    }

    private static Integer optionalInteger(Map<String, Object> row, String field) {
        Object value = requiredKey(row, field);
        if (value == null) {
            return null;
        }
        if (value instanceof Number number) {
            return number.intValue();
        }
        try {
            return Integer.valueOf(value.toString());
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Invalid employee pay-rate row integer field: " + field, e);
        }
    }

    private static BigDecimal optionalBigDecimal(Map<String, Object> row, String field) {
        Object value = requiredKey(row, field);
        if (value == null) {
            return null;
        }
        if (value instanceof BigDecimal decimal) {
            return decimal;
        }
        if (value instanceof Number number) {
            return new BigDecimal(number.toString());
        }
        try {
            return new BigDecimal(value.toString());
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Invalid employee pay-rate row decimal field: " + field, e);
        }
    }

    private static Object requiredKey(Map<String, Object> row, String field) {
        if (!row.containsKey(field)) {
            throw new IllegalArgumentException("Missing employee pay-rate row field: " + field);
        }
        return row.get(field);
    }
}
