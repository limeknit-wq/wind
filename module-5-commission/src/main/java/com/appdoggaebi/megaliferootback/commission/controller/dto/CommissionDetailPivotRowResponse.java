package com.appdoggaebi.megaliferootback.commission.controller.dto;

import java.util.Map;

public record CommissionDetailPivotRowResponse(
        String employeeCode,
        String employeeName,
        String insuranceCompanyName,
        String policyNumber,
        String contractDate,
        String productName,
        Long premium,
        Long convertedPremium,
        Integer paymentInstallment,
        Long paymentCommission,
        String businessUnitLeaderCode,
        String businessUnitLeaderName,
        String branchLeaderCode,
        String branchLeaderName,
        String subBranchLeaderCode,
        String subBranchLeaderName,
        String teamLeaderCode,
        String teamLeaderName,
        Long businessUnitLeaderCommission,
        Long branchLeaderCommission,
        Long subBranchLeaderCommission,
        Long teamLeaderCommission,
        String contractorName,
        String productCategory,
        String detailType,
        String status,
        String remarks,
        String headquartersName,
        String subBranchName,
        String teamName
) {
    public static CommissionDetailPivotRowResponse fromLegacyRow(Map<String, Object> row) {
        return new CommissionDetailPivotRowResponse(
                stringValue(required(row, "사원코드")),
                stringValue(required(row, "사원명")),
                stringValue(required(row, "보험사")),
                stringValue(required(row, "증권번호")),
                stringValue(required(row, "계약일자")),
                stringValue(required(row, "상품명")),
                longValue(required(row, "보험료")),
                longValue(required(row, "환산보험료")),
                intValue(required(row, "지급회차")),
                longValue(required(row, "지급수수료")),
                stringValue(required(row, "사업단장코드")),
                stringValue(required(row, "사업단장명")),
                stringValue(required(row, "지사장코드")),
                stringValue(required(row, "지사장명")),
                stringValue(required(row, "지점장코드")),
                stringValue(required(row, "지점장명")),
                stringValue(required(row, "팀장코드")),
                stringValue(required(row, "팀장명")),
                longValue(required(row, "사업단장수수료")),
                longValue(required(row, "지사장수수료")),
                longValue(required(row, "지점장수수료")),
                longValue(required(row, "팀장수수료")),
                stringValue(required(row, "계약자명")),
                stringValue(required(row, "상품종류")),
                stringValue(required(row, "구분")),
                stringValue(required(row, "상태")),
                stringValue(required(row, "비고")),
                stringValue(required(row, "본부")),
                stringValue(required(row, "지점")),
                stringValue(required(row, "팀"))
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
}
