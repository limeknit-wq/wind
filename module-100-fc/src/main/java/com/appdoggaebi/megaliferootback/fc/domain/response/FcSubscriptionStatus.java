package com.appdoggaebi.megaliferootback.fc.domain.response;

/**
 * 현재 FC 구독 상태 — 프론트 게이팅/구독 화면에서 사용.
 *
 * @param subscribed   "Basic 이상" 활성 구독 보유 여부 (게이팅 판단 기준)
 * @param plan         'Basic' | 'Premium' (미구독이면 null)
 * @param billingCycle '월결제' | '연결제' (미구독이면 null)
 * @param status       '활성' | '만료' | '취소' (미구독이면 null)
 * @param startedAt    구독 시작일 yyyy-MM-dd (미구독이면 null)
 * @param expiresAt    구독 만료일 yyyy-MM-dd (미구독이면 null)
 */
public record FcSubscriptionStatus(
        boolean subscribed,
        String plan,
        String billingCycle,
        String status,
        String startedAt,
        String expiresAt
) {
    public static FcSubscriptionStatus none() {
        return new FcSubscriptionStatus(false, null, null, null, null, null);
    }
}
