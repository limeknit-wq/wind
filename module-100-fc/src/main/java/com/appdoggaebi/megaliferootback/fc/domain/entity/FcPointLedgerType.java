package com.appdoggaebi.megaliferootback.fc.domain.entity;

public enum FcPointLedgerType {
    CHARGE,   // 충전 (결제 승인)
    USE,      // 사용 (상품 구매 등)
    REFUND,   // 환불 (결제 취소)
    EXPIRE,   // 만료
    ADJUST    // 관리자 수동 조정
}
