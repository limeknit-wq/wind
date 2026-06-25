package com.appdoggaebi.megaliferootback.commission.controller.dto;

import java.math.BigDecimal;
import java.util.Map;

public record TransferFundSpecRowResponse(
        String partnerCompany,
        String insurerName,
        String insurerType,
        String detailType,
        Long count,
        BigDecimal premium,
        BigDecimal convertedPremium,
        BigDecimal commission
) {
    public static TransferFundSpecRowResponse fromLegacyRow(Map<String, Object> row) {
        String partnerCompany = requiredString(row, "partnerCompany");
        return new TransferFundSpecRowResponse(
                partnerCompany,
                partnerCompany,
                requiredString(row, "insurerType"),
                requiredString(row, "detailType"),
                requiredLong(row, "count"),
                requiredBigDecimal(row, "premium"),
                requiredBigDecimal(row, "convertedPremium"),
                requiredBigDecimal(row, "commission")
        );
    }

    private static String requiredString(Map<String, Object> row, String field) {
        Object value = required(row, field);
        return value.toString();
    }

    private static Long requiredLong(Map<String, Object> row, String field) {
        Object value = required(row, field);
        if (value instanceof Number number) {
            return number.longValue();
        }
        return Long.valueOf(value.toString());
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
            throw new IllegalArgumentException("Invalid transfer fund spec amount field: " + field, e);
        }
    }

    private static Object required(Map<String, Object> row, String field) {
        if (!row.containsKey(field) || row.get(field) == null) {
            throw new IllegalArgumentException("Missing transfer fund spec field: " + field);
        }
        return row.get(field);
    }
}
