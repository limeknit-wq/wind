package com.appdoggaebi.megaliferootback.fc.domain.response;

/**
 * 결제 준비 응답.
 *
 * 프론트는 이 orderId 와 customerKey 를 사용해 토스 위젯 호출:
 * {@code tossPayments.widgets({ customerKey }).requestPayment({ orderId, orderName, ... })}
 */
public record FcPaymentPrepareResponse(
        String orderId,        // 토스에 그대로 전달할 주문 ID
        String customerKey,    // 위젯 customerKey (사원코드 기반 = 본인 식별)
        Long amount,           // 서버가 확정한 금액 (변조 방지 — 프론트는 그대로 사용)
        String orderName       // 서버가 확정한 주문명
) {}
