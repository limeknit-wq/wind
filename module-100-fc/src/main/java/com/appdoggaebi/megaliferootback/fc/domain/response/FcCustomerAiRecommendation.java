package com.appdoggaebi.megaliferootback.fc.domain.response;

/**
 * AI 추천 1건 응답. recommendedContact + todayAction 한 쌍.
 *
 * - recommendedContact: 전화/문자/방문/-
 * - todayAction: 구체적 행동 가이드 (1~3문장)
 */
public record FcCustomerAiRecommendation(
        Long id,
        String recommendedContact,
        String todayAction
) {}
