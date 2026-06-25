package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.annotation.JsonInclude;

import java.util.regex.Matcher;
import java.util.regex.Pattern;

@JsonInclude(JsonInclude.Include.NON_NULL)
public record UploadErrorRowResponse(
        Integer rowNumber,
        String field,
        String message,
        String rawValue
) {
    private static final Pattern LEGACY_ROW_ERROR = Pattern.compile("^행\\s+(\\d+)\\s*:\\s*(.*)$");

    static UploadErrorRowResponse fromLegacy(Object value) {
        if (value == null) {
            return new UploadErrorRowResponse(null, null, null, null);
        }
        String text = value.toString();
        Matcher matcher = LEGACY_ROW_ERROR.matcher(text);
        if (matcher.matches()) {
            return new UploadErrorRowResponse(Integer.parseInt(matcher.group(1)), null, matcher.group(2), null);
        }
        return new UploadErrorRowResponse(null, null, text, null);
    }
}
