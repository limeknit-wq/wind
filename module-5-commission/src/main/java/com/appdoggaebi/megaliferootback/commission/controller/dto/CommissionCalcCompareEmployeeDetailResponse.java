package com.appdoggaebi.megaliferootback.commission.controller.dto;

import java.math.BigDecimal;
import java.util.Map;

public record CommissionCalcCompareEmployeeDetailResponse(
        String employeeCode,
        String employeeName,
        String collectionEmployeeCode,
        String collectionEmployeeName,
        String policyNumber,
        Integer installment,
        String commissionType,
        String commissionTypeName,
        String commissionAggregationType,
        Long newPaymentAmount,
        Long legacyPaymentAmount,
        Long paymentAmountDiff,
        BigDecimal newPaymentRate,
        BigDecimal legacyPaymentRate,
        String contractDate,
        String insuranceCompanyCode,
        String insuranceCompanyName,
        Integer flatRateRuleSeq,
        String existenceType
) {
    public static CommissionCalcCompareEmployeeDetailResponse fromLegacyRow(Map<String, Object> row) {
        return new CommissionCalcCompareEmployeeDetailResponse(
                stringValue(required(row, "사원코드")),
                stringValue(row.get("사원명")),
                stringValue(required(row, "수금사원코드")),
                stringValue(row.get("수금사원명")),
                stringValue(required(row, "증권번호")),
                intValue(required(row, "회차")),
                stringValue(required(row, "수수료구분")),
                stringValue(required(row, "수수료구분명")),
                stringValue(required(row, "수수료집계구분")),
                longValue(required(row, "신규지급액")),
                longValue(required(row, "기존지급액")),
                longValue(required(row, "지급액차이")),
                decimalValue(required(row, "신규지급율")),
                decimalValue(required(row, "기존지급율")),
                stringValue(required(row, "계약일자")),
                stringValue(required(row, "보험사코드")),
                stringValue(row.get("보험사명")),
                intValue(required(row, "정률규정SEQ")),
                stringValue(required(row, "존재구분"))
        );
    }

    private static Object required(Map<String, Object> row, String alias) {
        if (!row.containsKey(alias)) {
            throw new IllegalArgumentException("Missing required column alias: " + alias);
        }
        return row.get(alias);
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

    private static BigDecimal decimalValue(Object value) {
        if (value instanceof BigDecimal decimal) {
            return decimal;
        }
        if (value instanceof Number number) {
            return BigDecimal.valueOf(number.doubleValue());
        }
        if (value == null) {
            return null;
        }
        return new BigDecimal(value.toString());
    }
}
