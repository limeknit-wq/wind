package com.appdoggaebi.megaliferootback.fc.payment.dto;

import com.appdoggaebi.megaliferootback.fc.payment.domain.FcPaymentPurpose;

/**
 * 결제 준비 요청. 프론트에서 결제 위젯 호출 직전에 보냄.
 *
 * - amount: 결제 예정 금액 (원 단위 정수)
 * - orderName: 토스 결제창에 노출되는 주문명 (≤100자)
 * - purpose: 현재는 POINT_CHARGE 만 사용
 */
public record FcPaymentPrepareRequest(
        FcPaymentPurpose purpose,
        Long amount,
        String orderName
) {}
