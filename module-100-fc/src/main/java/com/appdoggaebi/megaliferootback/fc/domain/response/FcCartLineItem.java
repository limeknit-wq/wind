package com.appdoggaebi.megaliferootback.fc.domain.response;

/**
 * 카트 1라인 응답. 잔여 카운트(stockAvailable)는 응답 시점에 root-common 풀에 조회해서 채움.
 * 카트 화면에서 라인별 잔여 표시 / 부족 시 자동 수량 조정에 사용.
 */
public record FcCartLineItem(
        Long id,
        String productType,         // DB_PURCHASE / EDU_PURCHASE
        String productKey,          // slug 또는 강의 식별자
        String productTitle,        // 사용자 표시명 (예: "차금차금 DB")
        Integer quantity,
        String regionGroup,         // ALL / SUDOGWON / ...
        String regionLabel,         // 사용자 표시 라벨 (예: "수도권 (서울·경기·인천)")
        Long unitPrice,             // 건당 가격 (DB는 productSlug 기준)
        Long stockAvailable,        // 풀 잔여 (DB_PURCHASE 만; EDU 는 null)
        String optionsJson,         // 향후 옵션
        String registeredAt
) {}
