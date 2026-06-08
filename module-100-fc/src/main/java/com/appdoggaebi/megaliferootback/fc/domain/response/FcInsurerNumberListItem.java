package com.appdoggaebi.megaliferootback.fc.domain.response;

/**
 * 보험사 번호 목록/상세 응답.
 * 전화번호는 DB 저장 형식(숫자만) 그대로 — 프론트가 formatPhoneNumber 적용하여 표시.
 */
public record FcInsurerNumberListItem(
        Long id,
        String insurer,
        String fax,
        String managerPhone,
        String memo,
        String registeredAt,
        String modifiedAt
) {}
