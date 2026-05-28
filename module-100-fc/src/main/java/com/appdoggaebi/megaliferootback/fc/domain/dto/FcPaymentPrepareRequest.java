package com.appdoggaebi.megaliferootback.fc.domain.dto;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcPaymentPurpose;

/**
 * 결제 준비 요청. 프론트에서 결제 위젯 호출 직전에 보냄.
 *
 * - purpose: POINT_CHARGE / DB_PURCHASE / EDU_PURCHASE / PURCHASE(레거시)
 * - amount: 토스로 결제할 현금 금액 (원 단위 정수, ≥100). 포인트 차감 후 금액
 * - orderName: 토스 결제창에 노출되는 주문명 (≤100자)
 * - pointsToUse: (옵션) 결제 시 사용할 포인트. PURCHASE 계열에서만 사용. null/0 이면 미사용
 */
public record FcPaymentPrepareRequest(
        FcPaymentPurpose purpose,
        Long amount,
        String orderName,
        Long pointsToUse,
        /** DB 스토어 상품 슬러그 — DB_PURCHASE 에서 필수. 예: "charge", "megacare". */
        String productSlug,
        /** 구매 수량 (DB 건수) — DB_PURCHASE/EDU_PURCHASE 에서 필수. */
        Integer quantity,
        /** 광역 지역 그룹 — DB_PURCHASE 에서 옵션. SUDOGWON/CHUNGCHEONG/YEONGNAM/HONAM/GANGWON_JEJU/ALL/null. */
        String regionGroup,
        /** 교육 상품 ID — EDU_PURCHASE 에서 필수. */
        Long educationProductId
) {}
