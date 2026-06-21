package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcSubscription;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcSubscriptionChangePreview;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcSubscriptionStatus;
import com.appdoggaebi.megaliferootback.fc.repository.FcSubscriptionQdslRepository;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.time.temporal.ChronoUnit;
import java.util.Map;
import java.util.Optional;

/**
 * FC 구독 상태 관리.
 *
 * <p>"Basic 이상" 활성 구독이 있어야 설계요청/보험청구/실적리포트 사용 가능.
 * {@link #isActive(String)} 가 게이팅(인터셉터/프론트)의 단일 진실 소스.
 * 결제 성공 시 {@link #activate(String, String, String, String)} 로 활성화.
 */
@Service
@RequiredArgsConstructor
public class FcSubscriptionService {

    private static final Logger log = LoggerFactory.getLogger(FcSubscriptionService.class);
    private static final DateTimeFormatter DATE_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd");

    /** 플랜 정가 (변조 방지·정산 단일 소스). [월결제, 연결제] */
    private static final Map<String, long[]> PLAN_PRICES = Map.of(
            "Basic", new long[]{10000L, 100000L},
            "Premium", new long[]{40000L, 400000L}
    );

    private final FcSubscriptionQdslRepository repository;

    /** 플랜+주기 정가. 알 수 없는 plan/cycle 이면 -1. */
    public long planPrice(String plan, String cycle) {
        long[] p = plan == null ? null : PLAN_PRICES.get(plan);
        if (p == null) return -1;
        return FcSubscription.CYCLE_YEARLY.equals(cycle) ? p[1] : p[0];
    }

    /** 게이팅 단일 진실 소스 — 본인이 현재 활성 구독을 보유하는지. */
    @Transactional(readOnly = true)
    public boolean isActive(String managerEmployeeCode) {
        if (managerEmployeeCode == null || managerEmployeeCode.isBlank()) return false;
        return repository.findActive(managerEmployeeCode, LocalDateTime.now()).isPresent();
    }

    /** 현재 구독 상태 응답 (미구독이면 subscribed=false). */
    @Transactional(readOnly = true)
    public FcSubscriptionStatus getStatus(String managerEmployeeCode) {
        return repository.findActive(managerEmployeeCode, LocalDateTime.now())
                .map(s -> new FcSubscriptionStatus(
                        true,
                        s.getPlan(),
                        s.getBillingCycle(),
                        s.getStatus(),
                        s.getStartedAt() == null ? null : s.getStartedAt().format(DATE_FMT),
                        s.getExpiresAt() == null ? null : s.getExpiresAt().format(DATE_FMT)
                ))
                .orElseGet(FcSubscriptionStatus::none);
    }

    /**
     * 구독 활성화 — 결제 성공 후 호출 (Phase 4: FcPaymentService post-confirm).
     * 만료일시는 결제주기에 따라 시작일 + 1개월/1년. 기존 활성 구독이 있으면 그 만료일에 이어붙임(연장).
     *
     * @param plan 'Basic' | 'Premium'
     * @param billingCycle '월결제' | '연결제'
     */
    @Transactional
    public FcSubscription activate(String managerEmployeeCode, String plan, String billingCycle, String orderId) {
        LocalDateTime now = LocalDateTime.now();
        // 기존 활성 구독이 남아있으면 그 만료일부터 연장 (중복 결제 시 손해 방지)
        LocalDateTime base = repository.findActive(managerEmployeeCode, now)
                .map(FcSubscription::getExpiresAt)
                .filter(e -> e.isAfter(now))
                .orElse(now);
        LocalDateTime expiresAt = FcSubscription.CYCLE_YEARLY.equals(billingCycle)
                ? base.plusYears(1)
                : base.plusMonths(1);
        FcSubscription saved = repository.save(
                FcSubscription.activate(managerEmployeeCode, plan, billingCycle, now, expiresAt, orderId));
        log.info("[Subscription.activate] noEmp={} plan={} cycle={} expiresAt={} orderId={}",
                managerEmployeeCode, plan, billingCycle, expiresAt, orderId);
        return saved;
    }

    // ───── 플랜/주기 전환 (업그레이드·주기변경·다운그레이드) ─────

    private static final String CHG_NEW = "NEW";
    private static final String CHG_RENEWAL = "RENEWAL";
    private static final String CHG_PRORATE = "PRORATE";
    private static final String CHG_CYCLE_UP = "CYCLE_UP";
    private static final String CHG_DOWNGRADE = "DOWNGRADE";

    private int tierOf(String plan) {
        return "Premium".equals(plan) ? 2 : 1; // Basic=1, Premium=2
    }

    /**
     * 목표(plan, cycle)로 전환 시 결제·적용 방식 미리보기.
     * - 미구독 → NEW(정가) / 동일 → RENEWAL(정가 연장)
     * - 같은 주기 상위 플랜 → PRORATE(차액, 만료유지)
     * - 월→연(동급 이상) → CYCLE_UP(잔여 크레딧 차감 + 새 1년)
     * - 하향(플랜↓ 또는 연→월) → DOWNGRADE(즉시 불가)
     */
    @Transactional(readOnly = true)
    public FcSubscriptionChangePreview computeChange(String noEmp, String targetPlan, String targetCycle) {
        long fullPrice = planPrice(targetPlan, targetCycle);
        FcSubscription cur = repository.findActive(noEmp, LocalDateTime.now()).orElse(null);
        // 현재 구독 정산 정보 (수식 표시용)
        long curPrice = cur == null ? 0 : planPrice(cur.getPlan(), cur.getBillingCycle());
        int rem = cur == null ? 0 : remainingDays(cur);
        int tot = cur == null ? 0 : (int) Math.max(1,
                ChronoUnit.DAYS.between(cur.getStartedAt().toLocalDate(), cur.getExpiresAt().toLocalDate()));

        if (fullPrice < 0 || (!FcSubscription.CYCLE_MONTHLY.equals(targetCycle) && !FcSubscription.CYCLE_YEARLY.equals(targetCycle))) {
            return new FcSubscriptionChangePreview(CHG_DOWNGRADE, false, cur != null, null, null, null,
                    targetPlan, targetCycle, 0, null, 0, Math.max(0, fullPrice), 0, 0, 0, "플랜/주기가 올바르지 않습니다.");
        }
        String curExp = cur == null ? null : cur.getExpiresAt().format(DATE_FMT);
        String curPlan = cur == null ? null : cur.getPlan();
        String curCycle = cur == null ? null : cur.getBillingCycle();

        if (cur == null) {
            String newExp = expiryFrom(LocalDateTime.now(), targetCycle).format(DATE_FMT);
            return new FcSubscriptionChangePreview(CHG_NEW, true, false, null, null, null,
                    targetPlan, targetCycle, fullPrice, newExp, 0, fullPrice, 0, 0, 0, null);
        }

        boolean sameCycle = targetCycle.equals(curCycle);
        boolean samePlan = targetPlan.equals(curPlan);
        int tCur = tierOf(curPlan), tTgt = tierOf(targetPlan);

        // 동일 플랜·주기 → 갱신(정가, 만료일 연장)
        if (sameCycle && samePlan) {
            String newExp = expiryFrom(cur.getExpiresAt(), targetCycle).format(DATE_FMT);
            return new FcSubscriptionChangePreview(CHG_RENEWAL, true, true, curPlan, curCycle, curExp,
                    targetPlan, targetCycle, fullPrice, newExp, 0, fullPrice, curPrice, rem, tot, null);
        }
        // 같은 주기 + 상위 플랜 → 차액 정산(만료일 유지)
        if (sameCycle && tTgt > tCur) {
            long diff = planPrice(targetPlan, targetCycle) - planPrice(curPlan, targetCycle);
            long amount = prorate(cur, diff);
            return new FcSubscriptionChangePreview(CHG_PRORATE, true, true, curPlan, curCycle, curExp,
                    targetPlan, targetCycle, amount, curExp, 0, fullPrice, curPrice, rem, tot, null);
        }
        // 월→연 (동급 이상) → 잔여 크레딧 차감 + 새 1년
        if (FcSubscription.CYCLE_YEARLY.equals(targetCycle) && FcSubscription.CYCLE_MONTHLY.equals(curCycle) && tTgt >= tCur) {
            long credit = unusedValue(cur);
            long amount = Math.max(0, fullPrice - credit);
            String newExp = expiryFrom(LocalDateTime.now(), targetCycle).format(DATE_FMT);
            return new FcSubscriptionChangePreview(CHG_CYCLE_UP, true, true, curPlan, curCycle, curExp,
                    targetPlan, targetCycle, amount, newExp, credit, fullPrice, curPrice, rem, tot,
                    "남은 " + curPlan + " 가치 " + credit + "원을 차감하고 새 1년 기간으로 전환됩니다.");
        }
        // 그 외 = 하향 → 즉시 불가, 만료 후 재구독
        return new FcSubscriptionChangePreview(CHG_DOWNGRADE, false, true, curPlan, curCycle, curExp,
                targetPlan, targetCycle, 0, curExp, 0, fullPrice, curPrice, rem, tot,
                "다운그레이드는 즉시 변경할 수 없습니다. 현재 구독 만료(" + curExp + ") 후 원하는 플랜으로 다시 구독해 주세요.");
    }

    /** 결제 검증·후처리용 결제 예상금액. 결제 불가(다운그레이드)면 -1. */
    @Transactional(readOnly = true)
    public long expectedChangeAmount(String noEmp, String targetPlan, String targetCycle) {
        FcSubscriptionChangePreview c = computeChange(noEmp, targetPlan, targetCycle);
        return c.payable() ? c.amount() : -1;
    }

    /** 전환 적용 — 결제 confirm 후처리에서 호출. */
    @Transactional
    public void applyChange(String noEmp, String targetPlan, String targetCycle, String orderId) {
        FcSubscriptionChangePreview c = computeChange(noEmp, targetPlan, targetCycle);
        FcSubscription cur = repository.findActive(noEmp, LocalDateTime.now()).orElse(null);
        switch (c.changeType()) {
            case CHG_PRORATE -> { // 만료일 유지, 플랜만 상향
                if (cur != null) cur.upgradeTo(targetPlan, orderId);
                else activate(noEmp, targetPlan, targetCycle, orderId);
            }
            case CHG_CYCLE_UP -> { // 새 1년 기간으로 갱신
                LocalDateTime now = LocalDateTime.now();
                if (cur != null) cur.renewTerm(targetPlan, targetCycle, now, expiryFrom(now, targetCycle), orderId);
                else activate(noEmp, targetPlan, targetCycle, orderId);
            }
            default -> activate(noEmp, targetPlan, targetCycle, orderId); // NEW / RENEWAL
        }
        log.info("[Subscription.applyChange] noEmp={} type={} → {} {} orderId={}",
                noEmp, c.changeType(), targetPlan, targetCycle, orderId);
    }

    private LocalDateTime expiryFrom(LocalDateTime base, String cycle) {
        return FcSubscription.CYCLE_YEARLY.equals(cycle) ? base.plusYears(1) : base.plusMonths(1);
    }

    /** 남은 기간 차액 정산 (diff × 남은일/전체일). */
    private long prorate(FcSubscription cur, long diff) {
        if (diff <= 0) return 0;
        long totalDays = Math.max(1, ChronoUnit.DAYS.between(cur.getStartedAt().toLocalDate(), cur.getExpiresAt().toLocalDate()));
        long remaining = Math.max(1, Math.min(totalDays, remainingDays(cur)));
        return Math.round((double) diff * remaining / totalDays);
    }

    /** 현재 구독의 미사용 가치 (현재 정가 × 남은일/전체일). 크레딧 차감용. */
    private long unusedValue(FcSubscription cur) {
        long price = planPrice(cur.getPlan(), cur.getBillingCycle());
        if (price <= 0) return 0;
        long totalDays = Math.max(1, ChronoUnit.DAYS.between(cur.getStartedAt().toLocalDate(), cur.getExpiresAt().toLocalDate()));
        long remaining = Math.max(0, Math.min(totalDays, remainingDays(cur)));
        return Math.round((double) price * remaining / totalDays);
    }

    private int remainingDays(FcSubscription cur) {
        long d = ChronoUnit.DAYS.between(LocalDate.now(), cur.getExpiresAt().toLocalDate());
        return (int) Math.max(0, d);
    }

    /** (테스트/운영 보조) 날짜 포맷 헬퍼 — 만료일 표시용. */
    public static String formatDate(LocalDate d) {
        return d == null ? null : d.format(DATE_FMT);
    }
}
