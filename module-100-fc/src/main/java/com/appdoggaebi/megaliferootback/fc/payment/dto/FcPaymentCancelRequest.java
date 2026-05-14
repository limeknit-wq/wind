package com.appdoggaebi.megaliferootback.fc.payment.dto;

/**
 * 결제 취소 요청.
 *
 * - cancelAmount null 이면 전체 취소, 값 있으면 부분 취소
 * - 가상계좌 환불 시 refundReceiveAccount 필수 (은행/계좌/예금주)
 */
public record FcPaymentCancelRequest(
        String cancelReason,
        Long cancelAmount,
        RefundAccount refundReceiveAccount
) {
    public record RefundAccount(String bank, String accountNumber, String holderName) {}
}
