package com.appdoggaebi.megaliferootback.fc.payment.client;

/**
 * 토스 Core API 에러 응답을 감싸는 예외.
 *
 * 토스 에러 응답 형식: {@code { "code": "INVALID_REQUEST", "message": "..." }}
 * HTTP 상태와 별개로 code/message 를 보존해서 호출측에서 분기 가능.
 */
public class TossApiException extends RuntimeException {

    private final int httpStatus;
    private final String code;

    public TossApiException(int httpStatus, String code, String message) {
        super("Toss API error: HTTP " + httpStatus + " code=" + code + " message=" + message);
        this.httpStatus = httpStatus;
        this.code = code == null ? "UNKNOWN" : code;
    }

    public int httpStatus() { return httpStatus; }
    public String code() { return code; }

    /** 멱등 처리 중이라 재시도가 안전한 케이스. */
    public boolean isIdempotentProcessing() {
        return "IDEMPOTENT_REQUEST_PROCESSING".equals(code);
    }
}
