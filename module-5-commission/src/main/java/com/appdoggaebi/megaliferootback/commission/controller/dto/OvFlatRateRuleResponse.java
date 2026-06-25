package com.appdoggaebi.megaliferootback.commission.controller.dto;

import java.math.BigDecimal;
import java.util.Map;

public record OvFlatRateRuleResponse(
        Integer seq,
        String ruleUnit,
        String storeCode,
        String fcCode,
        String policyNumber,
        String orgName,
        String fcName,
        String productCategory,
        String insuranceCompanyCode,
        String applyType,
        String startDate,
        String endDate,
        BigDecimal ovRate,
        String ovBasis,
        String ovCalcMethod,
        String ovRecipientCode,
        String ovRecipientPosition,
        String ovRecipientName,
        String remarks,
        String useYn,
        String ruleType,
        String registrar,
        String registerDate,
        String modifyDate
) {
    public static OvFlatRateRuleResponse fromLegacyRow(Map<String, Object> row) {
        return new OvFlatRateRuleResponse(
                requiredInteger(row, "SEQ"),
                optionalString(row, "규정단위"),
                requiredString(row, "지점코드"),
                optionalString(row, "FC코드"),
                optionalString(row, "증권번호"),
                optionalString(row, "조직명"),
                optionalString(row, "FC명"),
                optionalString(row, "보종"),
                optionalString(row, "보험사코드"),
                optionalString(row, "적용구분"),
                requiredString(row, "시작일"),
                requiredString(row, "종료일"),
                requiredBigDecimal(row, "OV비율"),
                requiredString(row, "OV기준"),
                requiredString(row, "OV산출방식"),
                optionalString(row, "OV수령자코드"),
                optionalString(row, "OV수령자직책"),
                optionalString(row, "OV수령자명"),
                optionalString(row, "비고"),
                optionalString(row, "사용여부"),
                optionalString(row, "규정타입"),
                optionalString(row, "등록자"),
                optionalString(row, "등록일자"),
                optionalString(row, "수정일자")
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
            throw new IllegalArgumentException("Invalid OV flat-rate rule integer field: " + field, e);
        }
    }

    private static String requiredString(Map<String, Object> row, String field) {
        return required(row, field).toString();
    }

    private static String optionalString(Map<String, Object> row, String field) {
        Object value = row.get(field);
        return value != null ? value.toString() : null;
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
            throw new IllegalArgumentException("Invalid OV flat-rate rule decimal field: " + field, e);
        }
    }

    private static Object required(Map<String, Object> row, String field) {
        if (!row.containsKey(field) || row.get(field) == null) {
            throw new IllegalArgumentException("Missing OV flat-rate rule field: " + field);
        }
        return row.get(field);
    }
}
