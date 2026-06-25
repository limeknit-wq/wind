package com.appdoggaebi.megaliferootback.commission.controller.dto;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;
import java.util.Set;

public record TransferFundPolicyDetailRowResponse(
        String employeeCode,
        String employeeName,
        String branchCode,
        String branchName,
        String subBranchCode,
        String subBranchName,
        String performanceMonth,
        String policyNumber,
        String contractCode,
        String paymentInstallment,
        String status,
        String monthStartType,
        String detailType,
        String organizationName,
        String recruitEmployee,
        String collectionEmployee,
        String contractDate,
        String contractorName,
        String paymentMethod,
        String productName,
        String insuranceType,
        BigDecimal premium,
        BigDecimal convertedPremium,
        String lastPaymentDate,
        String category,
        String detailCategory,
        String ledgerTableName,
        String remarks,
        String registrar,
        String systemDate,
        List<TransferFundPolicyCommissionCellResponse> commissionCells
) {
    private static final Set<String> FIXED_FIELDS = Set.of(
            "employeeCode",
            "employeeName",
            "branchCode",
            "branchName",
            "subBranchCode",
            "subBranchName",
            "performanceMonth",
            "policyNumber",
            "contractCode",
            "paymentInstallment",
            "status",
            "monthStartType",
            "detailType",
            "organizationName",
            "recruitEmployee",
            "collectionEmployee",
            "contractDate",
            "contractorName",
            "paymentMethod",
            "productName",
            "insuranceType",
            "premium",
            "convertedPremium",
            "lastPaymentDate",
            "category",
            "detailCategory",
            "ledgerTableName",
            "remarks",
            "registrar",
            "systemDate"
    );

    public static TransferFundPolicyDetailRowResponse fromLegacyRow(Map<String, Object> row) {
        return new TransferFundPolicyDetailRowResponse(
                requiredString(row, "employeeCode"),
                requiredString(row, "employeeName"),
                requiredString(row, "branchCode"),
                requiredString(row, "branchName"),
                requiredString(row, "subBranchCode"),
                requiredString(row, "subBranchName"),
                requiredString(row, "performanceMonth"),
                requiredString(row, "policyNumber"),
                requiredString(row, "contractCode"),
                requiredString(row, "paymentInstallment"),
                requiredString(row, "status"),
                requiredString(row, "monthStartType"),
                requiredString(row, "detailType"),
                requiredString(row, "organizationName"),
                requiredString(row, "recruitEmployee"),
                requiredString(row, "collectionEmployee"),
                requiredString(row, "contractDate"),
                requiredString(row, "contractorName"),
                requiredString(row, "paymentMethod"),
                requiredString(row, "productName"),
                requiredString(row, "insuranceType"),
                requiredBigDecimal(row, "premium"),
                requiredBigDecimal(row, "convertedPremium"),
                requiredString(row, "lastPaymentDate"),
                requiredString(row, "category"),
                requiredString(row, "detailCategory"),
                requiredString(row, "ledgerTableName"),
                requiredString(row, "remarks"),
                requiredString(row, "registrar"),
                requiredString(row, "systemDate"),
                commissionCells(row)
        );
    }

    private static List<TransferFundPolicyCommissionCellResponse> commissionCells(Map<String, Object> row) {
        return row.entrySet().stream()
                .filter(entry -> !FIXED_FIELDS.contains(entry.getKey()))
                .map(entry -> new TransferFundPolicyCommissionCellResponse(
                        entry.getKey(),
                        toBigDecimal(entry.getValue(), entry.getKey())
                ))
                .toList();
    }

    private static String requiredString(Map<String, Object> row, String field) {
        Object value = required(row, field);
        return value.toString();
    }

    private static BigDecimal requiredBigDecimal(Map<String, Object> row, String field) {
        return toBigDecimal(required(row, field), field);
    }

    private static BigDecimal toBigDecimal(Object value, String field) {
        if (value == null) {
            return BigDecimal.ZERO;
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
            throw new IllegalArgumentException("Invalid transfer fund policy-detail amount field: " + field, e);
        }
    }

    private static Object required(Map<String, Object> row, String field) {
        if (!row.containsKey(field) || row.get(field) == null) {
            throw new IllegalArgumentException("Missing transfer fund policy-detail field: " + field);
        }
        return row.get(field);
    }
}
