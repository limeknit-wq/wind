package com.appdoggaebi.megaliferootback.fc.payment.domain;

/**
 * 결제 목적 — 동일 결제 인프라를 충전 / 상품구매에 공통 사용.
 *
 * - POINT_CHARGE: 포인트 충전 (현재 구현). 승인 시 포인트 잔액 증가
 * - PURCHASE: 상품 구매 (향후 — Cart 결제). 승인 시 주문 활성화, 포인트 잔액 무관
 */
public enum FcPaymentPurpose {
    POINT_CHARGE,
    PURCHASE
}
