package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.annotation.JsonInclude;

import java.util.Map;

@JsonInclude(JsonInclude.Include.NON_NULL)
public record CommandResultResponse(
        Boolean result,
        String message,
        Integer deletedCount,
        Map<String, Integer> deletedCounts
) {
    public static CommandResultResponse ok(String message) {
        return new CommandResultResponse(true, message, null, null);
    }

    public static CommandResultResponse withDeletedCount(String message, Integer deletedCount) {
        return new CommandResultResponse(true, message, deletedCount, null);
    }

    public static CommandResultResponse withDeletedCounts(String message, Map<String, Integer> deletedCounts) {
        return new CommandResultResponse(true, message, null, deletedCounts);
    }

    public static CommandResultResponse error(String message) {
        return new CommandResultResponse(false, message, null, null);
    }
}
