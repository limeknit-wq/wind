package com.appdoggaebi.megaliferootback.fc.payment.dto;

/**
 * 결제 승인 요청. 프론트의 PaymentSuccess 페이지에서 successUrl 쿼리 파싱 후 호출.
 *
 * 토스가 successUrl 로 리다이렉트 시 보내는 3개 쿼리 파라미터를 그대로 전달:
 * - paymentKey: 토스 결제 키
 * - orderId: 가맹점이 prepare 에서 생성한 주문 ID
 * - amount: 사용자가 결제한 최종 금액 (서버 보관 금액과 비교 — 변조 방지)
 */
public record FcPaymentConfirmRequest(
        String paymentKey,
        String orderId,
        Long amount
) {}
