package com.appdoggaebi.megaliferootback.commission.controller.dto;

import java.math.BigDecimal;
import java.util.Map;

public record TransferFundInsurerDetailRowResponse(
        String commissionName,
        BigDecimal firstCommission,
        BigDecimal maintenanceCommission,
        BigDecimal total
) {
    public static TransferFundInsurerDetailRowResponse fromLegacyRow(Map<String, Object> row) {
        return new TransferFundInsurerDetailRowResponse(
                requiredString(row, "commissionName"),
                requiredBigDecimal(row, "firstCommission"),
                requiredBigDecimal(row, "maintenanceCommission"),
                requiredBigDecimal(row, "total")
        );
    }

    private static String requiredString(Map<String, Object> row, String field) {
        Object value = required(row, field);
        return value.toString();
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
            throw new IllegalArgumentException("Invalid transfer fund insurer-detail amount field: " + field, e);
        }
    }

    private static Object required(Map<String, Object> row, String field) {
        if (!row.containsKey(field) || row.get(field) == null) {
            throw new IllegalArgumentException("Missing transfer fund insurer-detail field: " + field);
        }
        return row.get(field);
    }
}
