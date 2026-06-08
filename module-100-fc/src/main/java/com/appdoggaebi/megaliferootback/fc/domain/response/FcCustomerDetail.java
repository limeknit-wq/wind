package com.appdoggaebi.megaliferootback.fc.domain.response;

import java.util.List;

/**
 * 고객 상세 응답. PlannerCustomerDetail.tsx에 1:1 매핑.
 *
 * - todayRecommendedContact: AI 추천 액션 종류 (전화/문자/방문/-)
 * - todayAction: AI 추천 구체적 행동 가이드 (1~3문장, AI 인사이트 카드 본문)
 * - todayActionStale: 오늘 계산 안 되어 있으면 true → 프론트가 즉시 ai-recommend 호출
 * - favorite: 즐겨찾기 여부
 */
public record FcCustomerDetail(
        Long id,
        String sourceType,
        Long dbStoreItemId,
        String campaignName,
        String name,
        Integer age,
        String gender,
        String phone,
        String birthDate,
        String occupation,
        String email,
        String region,
        String addressMain,
        String addressDetail,
        String dbTypeCode,
        String dbTypeLabel,
        String progressStatus,
        String consultAt,
        List<String> tags,
        String memo,
        String todayRecommendedContact,
        String todayAction,
        boolean todayActionStale,
        boolean favorite,
        // ── 사주풀이용 (선택 입력, null 가능) ──
        String calendarType,
        Integer birthHour,
        Integer birthMinute,
        /** 'SKT' / 'KT' / 'LG U+' / '알뜰폰' / null — 보고서 출력에서 인증 시 자동 채움용 */
        String mobileCarrier,
        /** 크레딧포유 ID 평문 (서버에서 AES 복호화). 없으면 null. */
        String credit4uId,
        /** 크레딧포유 비밀번호 평문 (서버에서 AES 복호화). 없으면 null. */
        String credit4uPassword,
        /** 크레딧포유 본인인증 방식 — 'SMS' / 'PASS' / null. */
        String credit4uAuthMethod,
        String registeredAt,
        String modifiedAt
) {}
