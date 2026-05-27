package com.appdoggaebi.megaliferootback.fc.domain.response;

public record FcPointLedgerItem(
        Long id,
        String type,         // CHARGE/USE/REFUND/EXPIRE/ADJUST
        long amount,
        long balanceAfter,
        Long paymentId,
        String orderId,      // 연결된 FC_결제.주문번호 (paymentId 있을 때만, 결제 상세 모달 점프용)
        String memo,
        String registeredAt
) {}
