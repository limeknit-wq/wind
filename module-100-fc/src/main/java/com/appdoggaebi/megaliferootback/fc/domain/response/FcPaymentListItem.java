package com.appdoggaebi.megaliferootback.fc.domain.response;

/** 결제 이력 목록 1행. */
public record FcPaymentListItem(
        Long id,
        String orderId,
        String purpose,
        String method,
        String orderName,
        Long requestedAmount,
        Long approvedAmount,
        String status,
        String requestedAt,
        String approvedAt
) {}
