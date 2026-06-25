package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.annotation.JsonInclude;

import java.util.List;

@JsonInclude(JsonInclude.Include.NON_NULL)
public record CommissionPageResponse<T>(
        Boolean result,
        String message,
        List<T> content,
        Long totalElements,
        Integer page,
        Integer size,
        Integer totalPages
) {
    public static <T> CommissionPageResponse<T> page(
            String message,
            List<T> content,
            long totalElements,
            int page,
            int size
    ) {
        return new CommissionPageResponse<>(
                true,
                message,
                content,
                totalElements,
                page,
                size,
                totalPages(totalElements, size)
        );
    }

    public static <T> CommissionPageResponse<T> errorWithTotal(String message) {
        return new CommissionPageResponse<>(false, message, List.of(), 0L, null, null, null);
    }

    private static int totalPages(long totalElements, int size) {
        if (size <= 0) {
            return 0;
        }
        return (int) Math.ceil((double) totalElements / size);
    }
}
