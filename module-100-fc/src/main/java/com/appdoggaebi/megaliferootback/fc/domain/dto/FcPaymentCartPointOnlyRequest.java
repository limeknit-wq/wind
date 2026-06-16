package com.appdoggaebi.megaliferootback.fc.domain.dto;

/**
 * 카트 100% 포인트 결제 — 토스 우회. 잔액 ≥ totalPoints 일 때만.
 *
 * <p>{@link FcPaymentCartPrepareRequest} 의 토스 결제 흐름과 동일하게 라인을 묶어 처리하지만,
 * 토스를 거치지 않고 즉시 차감 + 후처리.
 *
 * - cartLineIds: null/빈 리스트면 전체 카트, 아니면 선택된 라인만
 * - totalPoints: 사용할 포인트 (전액, 선택 라인 총액과 일치)
 * - orderName: 결제 record 식별용
 */
public record FcPaymentCartPointOnlyRequest(
        java.util.List<Long> cartLineIds,
        Long totalPoints,
        String orderName
) {}
