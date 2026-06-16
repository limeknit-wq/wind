package com.appdoggaebi.megaliferootback.fc.domain.response;

/**
 * 카트 1라인 응답. 잔여 카운트(stockAvailable)는 응답 시점에 root-common 풀에 조회해서 채움.
 * 카트 화면에서 라인별 잔여 표시 / 부족 시 자동 수량 조정에 사용.
 *
 * <p>EDU 라인은 root-common 카탈로그에서 title/unitPrice/thumbnailUrl/accessDays 를 enrichment 한다.
 * 카탈로그 조회 실패 시 title 만 productKey 로 폴백, 나머지는 null.
 */
public record FcCartLineItem(
        Long id,
        String productType,         // DB_PURCHASE / EDU_PURCHASE
        String productKey,          // slug 또는 강의 식별자
        String productTitle,        // 사용자 표시명 (예: "차금차금 DB")
        Integer quantity,
        String regionGroup,         // ALL / SUDOGWON / ... (EDU 는 항상 ALL)
        String regionLabel,         // 사용자 표시 라벨 — DB 만 의미 있음
        Long unitPrice,             // 건당 가격 (DB는 slug 메타, EDU 는 discountPrice ?: originalPrice)
        Long stockAvailable,        // 풀 잔여 (DB_PURCHASE 만; EDU 는 null)
        String optionsJson,         // 향후 옵션
        String registeredAt,
        String thumbnailUrl,        // EDU 강의 썸네일 (DB 는 null — 프론트가 slug 로 자체 매핑)
        Integer accessDays          // EDU 수강 일수 (null = 무제한, DB 는 null)
) {}
