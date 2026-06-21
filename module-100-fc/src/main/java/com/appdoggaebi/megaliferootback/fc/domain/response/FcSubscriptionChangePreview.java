package com.appdoggaebi.megaliferootback.fc.domain.response;

/**
 * 플랜/주기 전환 미리보기. 현재 구독 상태 + 목표(plan, cycle)에 따른 결제·적용 방식.
 *
 * <p>changeType:
 * <ul>
 *   <li>NEW       — 미구독 신규 결제 (정가, 새 기간)</li>
 *   <li>RENEWAL   — 동일 플랜·주기 재결제 (정가, 만료일에 기간 연장)</li>
 *   <li>PRORATE   — 같은 주기 상위 플랜 (Basic→Premium): 차액만, 만료일 유지</li>
 *   <li>CYCLE_UP  — 월→연 전환: 잔여 크레딧 차감 + 새 1년 기간</li>
 *   <li>DOWNGRADE — 하향(플랜↓ 또는 연→월): 즉시 불가, 만료 후 재구독 안내</li>
 * </ul>
 *
 * @param payable        지금 결제 가능 여부 (DOWNGRADE 면 false)
 * @param amount         결제할 금액 (payable=true 일 때)
 * @param newExpiresAt   적용 후 만료일 yyyy-MM-dd
 * @param credit         CYCLE_UP 시 차감된 잔여 크레딧 (0 이면 없음)
 * @param fullPrice      목표 플랜·주기 정가 (참고)
 * @param currentPrice   현재 플랜·주기 정가 (PRORATE 차액 수식 표시용, 미구독 시 0)
 * @param remainingDays  현재 구독 잔여 일수 (정산 분자)
 * @param totalDays      현재 구독 전체 기간 일수 (정산 분모)
 * @param note           안내 문구 (DOWNGRADE 등)
 */
public record FcSubscriptionChangePreview(
        String changeType,
        boolean payable,
        boolean hasActive,
        String currentPlan,
        String currentCycle,
        String currentExpiresAt,
        String targetPlan,
        String targetCycle,
        long amount,
        String newExpiresAt,
        long credit,
        long fullPrice,
        long currentPrice,
        int remainingDays,
        int totalDays,
        String note
) {}
