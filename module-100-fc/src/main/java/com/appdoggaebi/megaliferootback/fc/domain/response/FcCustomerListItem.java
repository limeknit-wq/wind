package com.appdoggaebi.megaliferootback.fc.domain.response;

import java.util.List;

/**
 * 고객 목록 1행. 프론트 PlannerCustomers.tsx 그리드에 1:1 매핑.
 *
 * - gender: '남성'/'여성'/'모름' (null이면 '모름'으로 변환됨)
 * - age: 생년월일로부터 계산
 * - tags: 태그1~3 중 null 아닌 것만
 * - region: 지역 (예: "서울 강남구") — 별도 컬럼
 * - address: 기본주소 + 상세주소 합본만 (region 폴백 없음 — 주소는 검색으로 등록된 정확한 주소만 표시)
 * - todayContact: AI 추천(전화/문자/방문/-) 또는 일정
 * - todayActionStale: 오늘추천계산일자 != 오늘 → true (프론트가 AI batch 재호출 대상으로 식별)
 * - favorite: 즐겨찾기 여부
 */
public record FcCustomerListItem(
        Long id,
        String name,
        Integer age,
        String birthDate,       // yyyy-MM-dd (자동완성·일정 등 정확 식별용)
        String gender,
        List<String> tags,
        String registeredAt,    // yyyy-MM-dd HH:mm
        String phone,
        String region,
        String address,
        String dbTypeCode,
        String dbTypeLabel,
        String progressStatus,
        String todayContact,    // 전화/문자/방문/일정/-
        String recentContactAt, // yyyy-MM-dd HH:mm, null
        boolean todayActionStale,
        boolean favorite
) {}
