package com.appdoggaebi.megaliferootback.fc.domain.dto;

/** 카트 라인 추가 — UNIQUE(담당자, 상품유형, 상품키, 지역그룹) 충돌 시 수량 합산. */
public record FcCartAddRequest(
        String productType,    // DB_PURCHASE 등
        String productKey,     // DB: slug, EDU: 강의 식별자
        Integer quantity,
        String regionGroup,    // null 또는 빈문자열이면 'ALL' 자동
        String optionsJson     // null 허용
) {}
