package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcSubscription;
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

    private final FcSubscriptionQdslRepository repository;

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

    /** (테스트/운영 보조) 날짜 포맷 헬퍼 — 만료일 표시용. */
    public static String formatDate(LocalDate d) {
        return d == null ? null : d.format(DATE_FMT);
    }
}
