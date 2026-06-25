package com.appdoggaebi.megaliferootback.commission.controller.dto;

import java.math.BigDecimal;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.Map;

final class CommissionRuleLegacyRow {

    private CommissionRuleLegacyRow() {
    }

    static String string(Map<String, Object> row, String alias) {
        Object value = required(row, alias);
        return value == null ? null : value.toString();
    }

    static Integer integer(Map<String, Object> row, String alias) {
        Object value = required(row, alias);
        if (value == null) {
            return null;
        }
        if (value instanceof Number number) {
            return number.intValue();
        }
        try {
            return Integer.valueOf(value.toString());
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Invalid integer column alias: " + alias, e);
        }
    }

    static BigDecimal decimal(Map<String, Object> row, String alias) {
        Object value = required(row, alias);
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
            throw new IllegalArgumentException("Invalid decimal column alias: " + alias, e);
        }
    }

    static String dateTimeString(Map<String, Object> row, String alias) {
        Object value = required(row, alias);
        if (value instanceof Timestamp timestamp) {
            return timestamp.toLocalDateTime().toString();
        }
        if (value instanceof LocalDateTime dateTime) {
            return dateTime.toString();
        }
        return value == null ? null : value.toString();
    }

    private static Object required(Map<String, Object> row, String alias) {
        if (!row.containsKey(alias)) {
            throw new IllegalArgumentException("Missing required column alias: " + alias);
        }
        return row.get(alias);
    }
}
