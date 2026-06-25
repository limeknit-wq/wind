package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.annotation.JsonInclude;

import java.util.Map;

@JsonInclude(JsonInclude.Include.NON_NULL)
public record CommissionPaymentListRowResponse(
        String employeeCode,
        String employeeName,
        String headquartersName,
        String branchName,
        String subBranchName,
        String centerName,
        String teamName,
        String policyNumber,
        String productInsuranceType,
        String productName,
        String contractDate,
        String partnerCompanyName,
        String contractor,
        String paymentMethod,
        Integer installment,
        String productCategory,
        String vehicleNumber,
        String detailType,
        String lastPaymentDate,
        String contractStatus,
        Long paidPremium,
        Long convertedPremium,
        Long oaConversion,
        Long recruitCommission,
        Long oaCommission,
        Long maintenanceCommission,
        Long refundCommission,
        Long otherCommission,
        Long totalCommission,
        Long totalExcludeOA,
        Long collectionCommission,
        Long autoProportional,
        Long autoPerformance,
        String partnerType,
        String insuranceType,
        String collectionEmployeeCode,
        String collectionEmployeeName,
        String collectionHeadquartersName,
        String collectionBranchName,
        String collectionSubBranchName,
        String collectionCenterName,
        String collectionTeamName
) {
    public static CommissionPaymentListRowResponse fromLegacyRow(Map<String, Object> row) {
        return new CommissionPaymentListRowResponse(
                string(row, "employeeCode"),
                string(row, "employeeName"),
                string(row, "headquartersName"),
                string(row, "branchName"),
                string(row, "subBranchName"),
                string(row, "centerName"),
                string(row, "teamName"),
                string(row, "policyNumber"),
                string(row, "productInsuranceType"),
                string(row, "productName"),
                string(row, "contractDate"),
                string(row, "partnerCompanyName"),
                string(row, "contractor"),
                string(row, "paymentMethod"),
                integer(row, "installment"),
                string(row, "productCategory"),
                string(row, "vehicleNumber"),
                string(row, "detailType"),
                string(row, "lastPaymentDate"),
                string(row, "contractStatus"),
                longValue(row, "paidPremium"),
                longValue(row, "convertedPremium"),
                longValue(row, "oaConversion"),
                longValue(row, "recruitCommission"),
                longValue(row, "oaCommission"),
                longValue(row, "maintenanceCommission"),
                longValue(row, "refundCommission"),
                longValue(row, "otherCommission"),
                longValue(row, "totalCommission"),
                longValue(row, "totalExcludeOA"),
                longValue(row, "collectionCommission"),
                longValue(row, "autoProportional"),
                longValue(row, "autoPerformance"),
                string(row, "partnerType"),
                string(row, "insuranceType"),
                string(row, "collectionEmployeeCode"),
                string(row, "collectionEmployeeName"),
                string(row, "collectionHeadquartersName"),
                string(row, "collectionBranchName"),
                string(row, "collectionSubBranchName"),
                string(row, "collectionCenterName"),
                string(row, "collectionTeamName")
        );
    }

    private static String string(Map<String, Object> row, String key) {
        Object value = row.get(key);
        return value == null ? null : value.toString();
    }

    private static Integer integer(Map<String, Object> row, String key) {
        Object value = row.get(key);
        if (value == null || value.toString().isBlank()) {
            return null;
        }
        if (value instanceof Number number) {
            return number.intValue();
        }
        return Integer.valueOf(value.toString());
    }

    private static Long longValue(Map<String, Object> row, String key) {
        Object value = row.get(key);
        if (value == null || value.toString().isBlank()) {
            return null;
        }
        if (value instanceof Number number) {
            return number.longValue();
        }
        return Long.valueOf(value.toString());
    }
}
