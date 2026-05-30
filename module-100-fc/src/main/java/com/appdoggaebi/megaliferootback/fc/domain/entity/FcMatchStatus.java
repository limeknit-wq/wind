package com.appdoggaebi.megaliferootback.fc.domain.entity;

/**
 * FC_영업궁합 상태 코드. 운세와 동일한 lazy + 폴링 패턴.
 * <ul>
 *   <li>{@link #PENDING} — Gemini 호출 진행 중 (클라이언트가 폴링)</li>
 *   <li>{@link #READY} — 분석 결과 채움 완료</li>
 *   <li>{@link #FAILED} — Gemini 호출 실패 (클라이언트가 retry 가능)</li>
 * </ul>
 */
public enum FcMatchStatus {
    PENDING("P"),
    READY("R"),
    FAILED("F");

    private final String code;

    FcMatchStatus(String code) { this.code = code; }

    public String getCode() { return code; }

    public static FcMatchStatus fromCode(String code) {
        for (FcMatchStatus s : values()) if (s.code.equals(code)) return s;
        throw new IllegalArgumentException("Unknown FcMatchStatus code: " + code);
    }
}
