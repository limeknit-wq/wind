package com.appdoggaebi.megaliferootback.commission.controller.dto;

import java.util.List;
import java.util.Map;
import java.util.Objects;

public record CommissionCalcCompareSummaryResponse(
        Integer newCount,
        Integer legacyCount,
        Long newFcTotal,
        Integer newFcEmpCnt,
        Long legacyFcTotal,
        Integer legacyFcEmpCnt,
        Long newOvTotal,
        Integer newOvCount,
        Long legacyOvTotal,
        Integer legacyOvCount,
        Integer fcDiffCount,
        List<FcDiffResponse> fcDiffs,
        Integer ovDiffCount,
        List<OvDiffResponse> ovDiffs,
        Integer newSummaryCount,
        Integer legacySummaryCount,
        Integer summaryDiffCount,
        List<SummaryDiffResponse> summaryDiffs
) {
    public static CommissionCalcCompareSummaryResponse fromLegacy(Map<String, Object> legacy) {
        Objects.requireNonNull(legacy, "legacy");
        List<FcDiffResponse> fcDiffs = rows(legacy.get("fcDiffs")).stream()
                .map(FcDiffResponse::fromLegacyRow)
                .toList();
        List<OvDiffResponse> ovDiffs = rows(legacy.get("ovDiffs")).stream()
                .map(OvDiffResponse::fromLegacyRow)
                .toList();
        List<SummaryDiffResponse> summaryDiffs = rows(legacy.get("summaryDiffs")).stream()
                .map(SummaryDiffResponse::fromLegacyRow)
                .toList();
        return new CommissionCalcCompareSummaryResponse(
                integerValue(legacy.get("newCount")),
                integerValue(legacy.get("legacyCount")),
                longValue(legacy.get("newFcTotal")),
                integerValue(legacy.get("newFcEmpCnt")),
                longValue(legacy.get("legacyFcTotal")),
                integerValue(legacy.get("legacyFcEmpCnt")),
                longValue(legacy.get("newOvTotal")),
                integerValue(legacy.get("newOvCount")),
                longValue(legacy.get("legacyOvTotal")),
                integerValue(legacy.get("legacyOvCount")),
                integerValue(legacy.get("fcDiffCount")),
                fcDiffs,
                integerValue(legacy.get("ovDiffCount")),
                ovDiffs,
                integerValue(legacy.get("newSummaryCount")),
                integerValue(legacy.get("legacySummaryCount")),
                integerValue(legacy.get("summaryDiffCount")),
                summaryDiffs
        );
    }

    public record FcDiffResponse(
            String employeeCode,
            String employeeName,
            String organization,
            Long newFc,
            Long legacyFc,
            Long difference
    ) {
        static FcDiffResponse fromLegacyRow(Map<String, Object> row) {
            return new FcDiffResponse(
                    stringValue(row.get("사원코드")),
                    stringValue(row.get("사원명")),
                    stringValue(row.get("조직")),
                    longValue(row.get("신규FC")),
                    longValue(row.get("기존FC")),
                    longValue(row.get("차이"))
            );
        }
    }

    public record OvDiffResponse(
            String employeeCode,
            String employeeName,
            String organization,
            Long newCount,
            Long legacyCount,
            Long countDifference,
            Long newOv,
            Long legacyOv,
            Long amountDifference
    ) {
        static OvDiffResponse fromLegacyRow(Map<String, Object> row) {
            return new OvDiffResponse(
                    stringValue(row.get("사원코드")),
                    stringValue(row.get("사원명")),
                    stringValue(row.get("조직")),
                    longValue(row.get("신규건수")),
                    longValue(row.get("기존건수")),
                    longValue(row.get("건수차이")),
                    longValue(row.get("신규OV")),
                    longValue(row.get("기존OV")),
                    longValue(row.get("금액차이"))
            );
        }
    }

    public record SummaryDiffResponse(
            String employeeCode,
            String employeeName,
            String organization,
            Long newActualPayment,
            Long legacyActualPayment,
            Long actualPaymentDifference,
            Long newPaidCommission,
            Long legacyPaidCommission,
            Long paidCommissionDifference,
            Long newRefundCommission,
            Long legacyRefundCommission,
            Long refundCommissionDifference,
            String existenceType
    ) {
        static SummaryDiffResponse fromLegacyRow(Map<String, Object> row) {
            return new SummaryDiffResponse(
                    stringValue(row.get("사원코드")),
                    stringValue(row.get("사원명")),
                    stringValue(row.get("조직")),
                    longValue(row.get("신규실지급액")),
                    longValue(row.get("기존실지급액")),
                    longValue(row.get("실지급액차이")),
                    longValue(row.get("신규지급수수료")),
                    longValue(row.get("기존지급수수료")),
                    longValue(row.get("지급수수료차이")),
                    longValue(row.get("신규환수수수료")),
                    longValue(row.get("기존환수수수료")),
                    longValue(row.get("환수수수료차이")),
                    stringValue(row.get("존재구분"))
            );
        }
    }

    private static String stringValue(Object value) {
        return value == null ? null : value.toString();
    }

    private static Long longValue(Object value) {
        if (value instanceof Number number) {
            return number.longValue();
        }
        if (value == null || value.toString().isBlank()) {
            return null;
        }
        return Long.valueOf(value.toString());
    }

    private static Integer integerValue(Object value) {
        if (value instanceof Number number) {
            return number.intValue();
        }
        if (value == null || value.toString().isBlank()) {
            return null;
        }
        return Integer.valueOf(value.toString());
    }

    private static List<Map<String, Object>> rows(Object value) {
        if (!(value instanceof List<?> list)) {
            return List.of();
        }
        return list.stream()
                .filter(Map.class::isInstance)
                .map(CommissionCalcCompareSummaryResponse::castRow)
                .toList();
    }

    @SuppressWarnings("unchecked")
    private static Map<String, Object> castRow(Object row) {
        return (Map<String, Object>) row;
    }
}
