package com.appdoggaebi.megaliferootback.fc.domain.response;

/**
 * 결제 단건 상세 응답.
 *
 * - status: READY/IN_PROGRESS/WAITING_FOR_DEPOSIT/DONE/CANCELED/PARTIAL_CANCELED/FAILED/EXPIRED
 * - virtualAccount: 가상계좌일 때만 채워짐 (그 외 null)
 */
public record FcPaymentDetail(
        Long id,
        String orderId,
        String paymentKey,
        String purpose,
        String method,
        String orderName,
        Long requestedAmount,
        Long approvedAmount,
        Long balanceAmount,
        Long pointsToUse,
        String productSlug,
        Integer quantity,
        String status,
        String requestedAt,
        String approvedAt,
        String failureCode,
        String failureMessage,
        VirtualAccount virtualAccount
) {
    public record VirtualAccount(
            String bankCode,
            String accountNumber,
            String depositorName,
            String dueDate
    ) {}
}
