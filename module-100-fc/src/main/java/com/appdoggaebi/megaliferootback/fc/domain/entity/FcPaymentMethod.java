package com.appdoggaebi.megaliferootback.fc.domain.entity;

/**
 * 결제수단. 토스 confirm 응답의 method 한글 문자열(영문 코드 동시 사용 가능).
 * DB에는 enum name으로 저장.
 */
public enum FcPaymentMethod {
    CARD,                // 카드
    VIRTUAL_ACCOUNT,     // 가상계좌
    TRANSFER,            // 계좌이체
    EASY_PAY,            // 간편결제 (카카오페이/네이버페이/토스페이 등)
    MOBILE_PHONE,        // 휴대폰
    GIFT_CERTIFICATE,    // 상품권
    FOREIGN_EASY_PAY,    // 해외 간편결제
    POINT_ONLY,          // 100% 포인트 결제 (토스 우회 — 잔액으로만 구매)
    UNKNOWN;

    /** 토스 한글 method 문자열을 enum으로 변환 (영문 코드도 같이 지원). */
    public static FcPaymentMethod fromToss(String raw) {
        if (raw == null) return UNKNOWN;
        return switch (raw) {
            case "카드", "CARD" -> CARD;
            case "가상계좌", "VIRTUAL_ACCOUNT" -> VIRTUAL_ACCOUNT;
            case "계좌이체", "TRANSFER" -> TRANSFER;
            case "간편결제", "EASY_PAY" -> EASY_PAY;
            case "휴대폰", "MOBILE_PHONE" -> MOBILE_PHONE;
            case "문화상품권", "도서문화상품권", "게임문화상품권", "GIFT_CERTIFICATE" -> GIFT_CERTIFICATE;
            case "FOREIGN_EASY_PAY" -> FOREIGN_EASY_PAY;
            default -> UNKNOWN;
        };
    }
}
