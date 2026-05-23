package com.appdoggaebi.megaliferootback.fc.domain.dto;

/**
 * 본인 프로필 수정 요청 (1차 범위).
 *
 * - birthDate: YYYYMMDD 8자리 또는 null/빈문자 (지우기 허용)
 * - 그 외는 빈문자 금지 (컨트롤러에서 검증)
 */
public record FcProfileUpdateRequest(
        String name,
        String email,
        String phone,
        String birthDate
) {}
