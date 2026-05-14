package com.appdoggaebi.megaliferootback.fc.payment.domain;

/**
 * 결제 상태 머신.
 *
 * 토스 Payment.status 8개에 가맹점 측 사전 상태(READY/EXPIRED/FAILED) 매핑.
 * - READY: 가맹점에서 prepare 호출, paymentKey 없음. 토스 결제창 미진입
 * - IN_PROGRESS: 토스 결제창에서 결제수단·인증 완료, confirm 호출 대기
 * - WAITING_FOR_DEPOSIT: 가상계좌 발급, 입금 대기 (DEPOSIT_CALLBACK 으로 DONE 전환)
 * - DONE: 승인 완료
 * - CANCELED / PARTIAL_CANCELED: 전체/부분 취소
 * - ABORTED: 승인 실패 (토스 측)
 * - EXPIRED: IN_PROGRESS 30분 무응답 또는 가상계좌 입금기한 초과
 * - FAILED: 가맹점 측에서 confirm 호출 실패로 기록 (사용자 fail 콜백)
 */
public enum FcPaymentStatus {
    READY,
    IN_PROGRESS,
    WAITING_FOR_DEPOSIT,
    DONE,
    CANCELED,
    PARTIAL_CANCELED,
    ABORTED,
    EXPIRED,
    FAILED;

    public static FcPaymentStatus fromTossOrNull(String raw) {
        if (raw == null) return null;
        try { return valueOf(raw); } catch (IllegalArgumentException e) { return null; }
    }
}
