package com.appdoggaebi.megaliferootback.fc.domain.response;

/**
 * 고객 음성 파일 1행.
 *
 * - durationSeconds: 클라이언트가 업로드 시 함께 전달 (HTML5 audio metadata)
 * - aiAnalysisResult: AI 분석 추천 스크립트. null=미분석
 * - analyzedAt: yyyy-MM-dd HH:mm, null=미분석
 */
public record FcCustomerVoiceItem(
        Long id,
        String fileName,
        Long fileSize,
        Integer durationSeconds,
        String aiAnalysisResult,
        String analyzedAt,
        String registeredAt
) {}
