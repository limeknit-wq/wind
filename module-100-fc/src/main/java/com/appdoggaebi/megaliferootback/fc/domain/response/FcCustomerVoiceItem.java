package com.appdoggaebi.megaliferootback.fc.domain.response;

/**
 * 고객 음성 파일 1행.
 *
 * <ul>
 *   <li>{@code durationSeconds} — 클라이언트가 업로드 시 함께 전달 (HTML5 audio metadata)</li>
 *   <li>{@code aiAnalysisResult} — AI 분석 추천 스크립트. analysisStatus=READY 또는 직전 분석 보존본</li>
 *   <li>{@code analyzedAt} — yyyy-MM-dd HH:mm. null=미분석 또는 첫 분석 처리 중</li>
 *   <li>{@code analysisStatus} — idle / processing / ready / failed. 프론트는 processing 이면 3초 폴링</li>
 *   <li>{@code analysisStartedAt} — PROCESSING 진입 시각 (yyyy-MM-dd HH:mm:ss). 프론트가 경과 시간 표시용</li>
 *   <li>{@code analysisError} — FAILED 사유. ready/idle 면 null</li>
 * </ul>
 */
public record FcCustomerVoiceItem(
        Long id,
        String fileName,
        Long fileSize,
        Integer durationSeconds,
        String aiAnalysisResult,
        String analyzedAt,
        String registeredAt,
        String analysisStatus,
        String analysisStartedAt,
        String analysisError
) {}
