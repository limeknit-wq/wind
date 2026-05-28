package com.appdoggaebi.megaliferootback.fc.domain.dto;

/**
 * 카트 결제 prepare 요청. cart 라인을 한 결제 record 로 묶어서 처리.
 * 백엔드는 본인 카트 전체 또는 lineIds 만 골라서 결제 진행.
 *
 * - cartLineIds: null/빈 리스트면 전체 카트, 아니면 선택된 라인만
 * - amount: 토스로 결제할 현금 금액 (포인트 차감 후)
 * - pointsToUse: 포인트 사용량 (옵션)
 * - orderName: 토스 결제창 노출용
 */
public record FcPaymentCartPrepareRequest(
        java.util.List<Long> cartLineIds,
        Long amount,
        String orderName,
        Long pointsToUse
) {}
