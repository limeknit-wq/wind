package com.appdoggaebi.megaliferootback.commission.controller.dto;

import java.math.BigDecimal;
import java.util.Map;

public record CommissionMcbRegisterRowResponse(
        Integer seq,
        String inputDate,
        String headquartersCode,
        String headquartersName,
        String branchCode,
        String branchName,
        String subBranchCode,
        String subBranchName,
        String centerCode,
        String centerName,
        String teamCode,
        String teamName,
        String employeeCode,
        String employeeName,
        String positionName,
        String resignedStatus,
        String insuranceCompanyType,
        String insuranceCompanyCode,
        String insuranceCompanyName,
        String productInsuranceType,
        Integer paymentStart,
        Integer paymentEnd,
        String paymentCycle,
        String productCode,
        String productName,
        String paymentBasis,
        String paymentDateValue,
        String commissionPositionGrade,
        String startDate,
        String endDate,
        Integer totalPaymentInstallment,
        BigDecimal totalPaymentRate,
        Integer advancePaymentMonth,
        BigDecimal overdue,
        BigDecimal collectionTransfer,
        String insuranceGuarantee,
        String firstPaymentBasis,
        BigDecimal accumulationRate,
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
        BigDecimal payRate60,
        String endType,
        String category
) {
    public static CommissionMcbRegisterRowResponse fromLegacyRow(Map<String, Object> row) {
        return new CommissionMcbRegisterRowResponse(
                optionalInteger(row, "seq"),
                optionalString(row, "inputDate"),
                optionalString(row, "headquartersCode"),
                optionalString(row, "headquartersName"),
                optionalString(row, "branchCode"),
                optionalString(row, "branchName"),
                optionalString(row, "subBranchCode"),
                optionalString(row, "subBranchName"),
                optionalString(row, "centerCode"),
                optionalString(row, "centerName"),
                optionalString(row, "teamCode"),
                optionalString(row, "teamName"),
                optionalString(row, "employeeCode"),
                optionalString(row, "employeeName"),
                optionalString(row, "positionName"),
                optionalString(row, "resignedStatus"),
                optionalString(row, "insuranceCompanyType"),
                optionalString(row, "insuranceCompanyCode"),
                optionalString(row, "insuranceCompanyName"),
                optionalString(row, "productInsuranceType"),
                optionalInteger(row, "paymentStart"),
                optionalInteger(row, "paymentEnd"),
                optionalString(row, "paymentCycle"),
                optionalString(row, "productCode"),
                optionalString(row, "productName"),
                optionalString(row, "paymentBasis"),
                optionalString(row, "paymentDateValue"),
                optionalString(row, "commissionPositionGrade"),
                optionalString(row, "startDate"),
                optionalString(row, "endDate"),
                optionalInteger(row, "totalPaymentInstallment"),
                optionalBigDecimal(row, "totalPaymentRate"),
                optionalInteger(row, "advancePaymentMonth"),
                optionalBigDecimal(row, "overdue"),
                optionalBigDecimal(row, "collectionTransfer"),
                optionalString(row, "insuranceGuarantee"),
                optionalString(row, "firstPaymentBasis"),
                optionalBigDecimal(row, "accumulationRate"),
                optionalBigDecimal(row, "payRate01"),
                optionalBigDecimal(row, "payRate02"),
                optionalBigDecimal(row, "payRate03"),
                optionalBigDecimal(row, "payRate04"),
                optionalBigDecimal(row, "payRate05"),
                optionalBigDecimal(row, "payRate06"),
                optionalBigDecimal(row, "payRate07"),
                optionalBigDecimal(row, "payRate08"),
                optionalBigDecimal(row, "payRate09"),
                optionalBigDecimal(row, "payRate10"),
                optionalBigDecimal(row, "payRate11"),
                optionalBigDecimal(row, "payRate12"),
                optionalBigDecimal(row, "payRate13"),
                optionalBigDecimal(row, "payRate14"),
                optionalBigDecimal(row, "payRate15"),
                optionalBigDecimal(row, "payRate16"),
                optionalBigDecimal(row, "payRate17"),
                optionalBigDecimal(row, "payRate18"),
                optionalBigDecimal(row, "payRate19"),
                optionalBigDecimal(row, "payRate20"),
                optionalBigDecimal(row, "payRate21"),
                optionalBigDecimal(row, "payRate22"),
                optionalBigDecimal(row, "payRate23"),
                optionalBigDecimal(row, "payRate24"),
                optionalBigDecimal(row, "payRate25"),
                optionalBigDecimal(row, "payRate26"),
                optionalBigDecimal(row, "payRate27"),
                optionalBigDecimal(row, "payRate28"),
                optionalBigDecimal(row, "payRate29"),
                optionalBigDecimal(row, "payRate30"),
                optionalBigDecimal(row, "payRate31"),
                optionalBigDecimal(row, "payRate32"),
                optionalBigDecimal(row, "payRate33"),
                optionalBigDecimal(row, "payRate34"),
                optionalBigDecimal(row, "payRate35"),
                optionalBigDecimal(row, "payRate36"),
                optionalBigDecimal(row, "payRate37"),
                optionalBigDecimal(row, "payRate38"),
                optionalBigDecimal(row, "payRate39"),
                optionalBigDecimal(row, "payRate40"),
                optionalBigDecimal(row, "payRate41"),
                optionalBigDecimal(row, "payRate42"),
                optionalBigDecimal(row, "payRate43"),
                optionalBigDecimal(row, "payRate44"),
                optionalBigDecimal(row, "payRate45"),
                optionalBigDecimal(row, "payRate46"),
                optionalBigDecimal(row, "payRate47"),
                optionalBigDecimal(row, "payRate48"),
                optionalBigDecimal(row, "payRate49"),
                optionalBigDecimal(row, "payRate50"),
                optionalBigDecimal(row, "payRate51"),
                optionalBigDecimal(row, "payRate52"),
                optionalBigDecimal(row, "payRate53"),
                optionalBigDecimal(row, "payRate54"),
                optionalBigDecimal(row, "payRate55"),
                optionalBigDecimal(row, "payRate56"),
                optionalBigDecimal(row, "payRate57"),
                optionalBigDecimal(row, "payRate58"),
                optionalBigDecimal(row, "payRate59"),
                optionalBigDecimal(row, "payRate60"),
                optionalString(row, "endType"),
                optionalString(row, "category")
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
            throw new IllegalArgumentException("Invalid MCB register integer field: " + field, e);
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
            throw new IllegalArgumentException("Invalid MCB register decimal field: " + field, e);
        }
    }

    private static Object requiredKey(Map<String, Object> row, String field) {
        if (!row.containsKey(field)) {
            throw new IllegalArgumentException("Missing MCB register field: " + field);
        }
        return row.get(field);
    }
}
