package com.appdoggaebi.megaliferootback.fc.domain.entity;

/**
 * 결제 목적.
 *
 * - POINT_CHARGE: 포인트 충전. 승인 시 포인트 잔액 증가. 취소 가능(잔액 충분 시)
 * - DB_PURCHASE: DB 스토어 구매. 승인 시 FC_고객 자동 적재 + 포인트 차감. 취소 불가
 * - EDU_PURCHASE: 교육·특강 구매. 승인 시 (TODO) 수강권 발급 + 포인트 차감. 취소 불가
 * - SUBSCRIPTION: 유료 플랜(Basic/Premium) 구독. 승인 시 FC_구독 활성화. 취소 불가.
 *   (plan 은 productSlug, 결제주기는 regionGroup 컬럼에 운반)
 */
public enum FcPaymentPurpose {
    POINT_CHARGE,
    DB_PURCHASE,
    EDU_PURCHASE,
    SUBSCRIPTION;

    /** 상품 구매 계열(포인트 사용/주문 후처리 대상) 여부. */
    public boolean isPurchase() {
        return this == DB_PURCHASE || this == EDU_PURCHASE;
    }
}
