package com.appdoggaebi.megaliferootback.fc.domain.entity;

/**
 * 고객 음성 AI 분석 상태.
 *
 * <ul>
 *   <li>{@link #IDLE} — 한 번도 분석 안 함 (업로드 직후 기본값)</li>
 *   <li>{@link #PROCESSING} — Gemini 호출 진행 중. 프론트가 폴링해야 함</li>
 *   <li>{@link #READY} — 분석 완료, {@code aiAnalysisResult} 채워짐</li>
 *   <li>{@link #FAILED} — 분석 실패, {@code analysisError} 에 사유. 재시도 가능</li>
 * </ul>
 */
public enum FcCustomerVoiceAnalysisStatus {
    IDLE("I"),
    PROCESSING("P"),
    READY("R"),
    FAILED("F");

    private final String code;

    FcCustomerVoiceAnalysisStatus(String code) { this.code = code; }

    public String getCode() { return code; }

    public static FcCustomerVoiceAnalysisStatus fromCode(String code) {
        for (FcCustomerVoiceAnalysisStatus s : values()) if (s.code.equals(code)) return s;
        throw new IllegalArgumentException("Unknown FcCustomerVoiceAnalysisStatus code: " + code);
    }
}
