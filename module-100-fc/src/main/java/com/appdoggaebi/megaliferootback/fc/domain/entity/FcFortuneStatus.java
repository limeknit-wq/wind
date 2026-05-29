package com.appdoggaebi.megaliferootback.fc.domain.entity;

/**
 * FC_운세 상태 코드.
 * <ul>
 *   <li>{@link #PENDING} — Gemini 호출 진행 중 (클라이언트가 폴링해야 함)</li>
 *   <li>{@link #READY} — 운세 데이터 채움 완료</li>
 *   <li>{@link #FAILED} — Gemini 호출 실패 (클라이언트가 retry 가능)</li>
 * </ul>
 */
public enum FcFortuneStatus {
    PENDING("P"),
    READY("R"),
    FAILED("F");

    private final String code;

    FcFortuneStatus(String code) { this.code = code; }

    public String getCode() { return code; }

    public static FcFortuneStatus fromCode(String code) {
        for (FcFortuneStatus s : values()) if (s.code.equals(code)) return s;
        throw new IllegalArgumentException("Unknown FcFortuneStatus code: " + code);
    }
}
