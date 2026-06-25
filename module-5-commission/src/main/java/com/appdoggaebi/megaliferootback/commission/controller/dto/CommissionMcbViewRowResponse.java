package com.appdoggaebi.megaliferootback.commission.controller.dto;

import java.math.BigDecimal;
import java.util.Map;

public record CommissionMcbViewRowResponse(
        String headquartersCode,
        String insuranceCompanyCode,
        String startDate,
        String endDate,
        String productInsuranceType,
        Integer totalPaymentInstallment,
        Integer advancePaymentMonth,
        String insuranceCompanyName,
        BigDecimal payRate01,
        BigDecimal payRate02,
        BigDecimal payRate03,
        BigDecimal payRate04,
        BigDecimal payRate05,
        BigDecimal payRate06,
        BigDecimal payRate07,
        BigDecimal payRate08,
        BigDecimal payRate09,
        BigDecimal payRate10,
        BigDecimal payRate11,
        BigDecimal payRate12,
        BigDecimal payRate13,
        BigDecimal payRate14,
        BigDecimal payRate15,
        BigDecimal payRate16,
        BigDecimal payRate17,
        BigDecimal payRate18,
        BigDecimal payRate19,
        BigDecimal payRate20,
        BigDecimal payRate21,
        BigDecimal payRate22,
        BigDecimal payRate23,
        BigDecimal payRate24,
        BigDecimal payRate25,
        BigDecimal payRate26,
        BigDecimal payRate27,
        BigDecimal payRate28,
        BigDecimal payRate29,
        BigDecimal payRate30,
        BigDecimal payRate31,
        BigDecimal payRate32,
        BigDecimal payRate33,
        BigDecimal payRate34,
        BigDecimal payRate35,
        BigDecimal payRate36,
        BigDecimal payRate37,
        BigDecimal payRate38,
        BigDecimal payRate39,
        BigDecimal payRate40,
        BigDecimal payRate41,
        BigDecimal payRate42,
        BigDecimal payRate43,
        BigDecimal payRate44,
        BigDecimal payRate45,
        BigDecimal payRate46,
        BigDecimal payRate47,
        BigDecimal payRate48,
        BigDecimal payRate49,
        BigDecimal payRate50,
        BigDecimal payRate51,
        BigDecimal payRate52,
        BigDecimal payRate53,
        BigDecimal payRate54,
        BigDecimal payRate55,
        BigDecimal payRate56,
        BigDecimal payRate57,
        BigDecimal payRate58,
        BigDecimal payRate59,
        BigDecimal payRate60
) {
    public static CommissionMcbViewRowResponse fromLegacyRow(Map<String, Object> row) {
        return new CommissionMcbViewRowResponse(
                requiredString(row, "headquartersCode"),
                requiredString(row, "insuranceCompanyCode"),
                requiredString(row, "startDate"),
                requiredString(row, "endDate"),
                requiredString(row, "productInsuranceType"),
                requiredInteger(row, "totalPaymentInstallment"),
                requiredInteger(row, "advancePaymentMonth"),
                requiredString(row, "insuranceCompanyName"),
                requiredBigDecimal(row, "payRate01"),
                requiredBigDecimal(row, "payRate02"),
                requiredBigDecimal(row, "payRate03"),
                requiredBigDecimal(row, "payRate04"),
                requiredBigDecimal(row, "payRate05"),
                requiredBigDecimal(row, "payRate06"),
                requiredBigDecimal(row, "payRate07"),
                requiredBigDecimal(row, "payRate08"),
                requiredBigDecimal(row, "payRate09"),
                requiredBigDecimal(row, "payRate10"),
                requiredBigDecimal(row, "payRate11"),
                requiredBigDecimal(row, "payRate12"),
                requiredBigDecimal(row, "payRate13"),
                requiredBigDecimal(row, "payRate14"),
                requiredBigDecimal(row, "payRate15"),
                requiredBigDecimal(row, "payRate16"),
                requiredBigDecimal(row, "payRate17"),
                requiredBigDecimal(row, "payRate18"),
                requiredBigDecimal(row, "payRate19"),
                requiredBigDecimal(row, "payRate20"),
                requiredBigDecimal(row, "payRate21"),
                requiredBigDecimal(row, "payRate22"),
                requiredBigDecimal(row, "payRate23"),
                requiredBigDecimal(row, "payRate24"),
                requiredBigDecimal(row, "payRate25"),
                requiredBigDecimal(row, "payRate26"),
                requiredBigDecimal(row, "payRate27"),
                requiredBigDecimal(row, "payRate28"),
                requiredBigDecimal(row, "payRate29"),
                requiredBigDecimal(row, "payRate30"),
                requiredBigDecimal(row, "payRate31"),
                requiredBigDecimal(row, "payRate32"),
                requiredBigDecimal(row, "payRate33"),
                requiredBigDecimal(row, "payRate34"),
                requiredBigDecimal(row, "payRate35"),
                requiredBigDecimal(row, "payRate36"),
                requiredBigDecimal(row, "payRate37"),
                requiredBigDecimal(row, "payRate38"),
                requiredBigDecimal(row, "payRate39"),
                requiredBigDecimal(row, "payRate40"),
                requiredBigDecimal(row, "payRate41"),
                requiredBigDecimal(row, "payRate42"),
                requiredBigDecimal(row, "payRate43"),
                requiredBigDecimal(row, "payRate44"),
                requiredBigDecimal(row, "payRate45"),
                requiredBigDecimal(row, "payRate46"),
                requiredBigDecimal(row, "payRate47"),
                requiredBigDecimal(row, "payRate48"),
                requiredBigDecimal(row, "payRate49"),
                requiredBigDecimal(row, "payRate50"),
                requiredBigDecimal(row, "payRate51"),
                requiredBigDecimal(row, "payRate52"),
                requiredBigDecimal(row, "payRate53"),
                requiredBigDecimal(row, "payRate54"),
                requiredBigDecimal(row, "payRate55"),
                requiredBigDecimal(row, "payRate56"),
                requiredBigDecimal(row, "payRate57"),
                requiredBigDecimal(row, "payRate58"),
                requiredBigDecimal(row, "payRate59"),
                requiredBigDecimal(row, "payRate60")
        );
    }

    private static String requiredString(Map<String, Object> row, String field) {
        Object value = required(row, field);
        return value != null ? value.toString() : "";
    }

    private static Integer requiredInteger(Map<String, Object> row, String field) {
        Object value = required(row, field);
        if (value == null) {
            return null;
        }
        if (value instanceof Number number) {
            return number.intValue();
        }
        try {
            return Integer.valueOf(value.toString());
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Invalid MCB view integer field: " + field, e);
        }
    }

    private static BigDecimal requiredBigDecimal(Map<String, Object> row, String field) {
        Object value = required(row, field);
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
            throw new IllegalArgumentException("Invalid MCB view decimal field: " + field, e);
        }
    }

    private static Object required(Map<String, Object> row, String field) {
        if (!row.containsKey(field)) {
            throw new IllegalArgumentException("Missing MCB view field: " + field);
        }
        return row.get(field);
    }
}
