package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.annotation.JsonInclude;

import java.util.List;
import java.util.Map;

@JsonInclude(JsonInclude.Include.NON_NULL)
public record CommissionUploadResultResponse(
        Boolean result,
        String message,
        String uploadId,
        Integer totalRows,
        Integer successRows,
        Integer failedRows,
        List<UploadErrorRowResponse> errors
) {
    public static CommissionUploadResultResponse fromLegacy(String uploadId, Map<String, Object> legacy) {
        int successRows = intValue(legacy.get("successCount"));
        int failedRows = intValue(legacy.get("skipCount"));
        return new CommissionUploadResultResponse(
                booleanValue(legacy.get("result")),
                stringValue(legacy.get("message")),
                uploadId,
                successRows + failedRows,
                successRows,
                failedRows,
                errorRows(legacy.get("errors"))
        );
    }

    private static Boolean booleanValue(Object value) {
        if (value instanceof Boolean booleanValue) {
            return booleanValue;
        }
        if (value == null) {
            return null;
        }
        return Boolean.valueOf(value.toString());
    }

    private static String stringValue(Object value) {
        return value == null ? null : value.toString();
    }

    private static int intValue(Object value) {
        if (value instanceof Number number) {
            return number.intValue();
        }
        if (value == null) {
            return 0;
        }
        return Integer.parseInt(value.toString());
    }

    private static List<UploadErrorRowResponse> errorRows(Object value) {
        if (value instanceof List<?> list) {
            return list.stream()
                    .map(UploadErrorRowResponse::fromLegacy)
                    .toList();
        }
        return List.of();
    }
}
