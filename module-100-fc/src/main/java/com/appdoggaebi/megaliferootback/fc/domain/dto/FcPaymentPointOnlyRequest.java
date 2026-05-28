package com.appdoggaebi.megaliferootback.fc.domain.dto;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcPaymentPurpose;

/**
 * 100% 포인트 결제 — 토스 우회.
 *
 * <p>잔액 ≥ totalPoints 일 때만 가능. 토스 호출 없이 즉시 포인트 차감 + 후처리(풀 적재 등).
 * POINT_CHARGE 는 허용 안 함(포인트로 포인트 충전 의미 없음).
 */
public record FcPaymentPointOnlyRequest(
        FcPaymentPurpose purpose,     // DB_PURCHASE / EDU_PURCHASE
        Long totalPoints,             // 사용할 포인트 (전액)
        String orderName,
        String productSlug,           // DB_PURCHASE 필수
        Integer quantity,             // DB_PURCHASE/EDU_PURCHASE 필수
        String regionGroup,           // DB_PURCHASE 옵션
        Long educationProductId       // EDU_PURCHASE 필수
) {}
