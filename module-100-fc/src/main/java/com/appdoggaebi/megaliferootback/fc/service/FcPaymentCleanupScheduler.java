package com.appdoggaebi.megaliferootback.fc.service;

import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/**
 * 결제 청소 스케줄러.
 *
 * <p>5분마다 두 가지 정리:
 * <ul>
 *   <li>READY + paymentKey NULL + 등록일시 15분 이상 경과 → DELETE
 *       (사용자가 결제창 닫을 때 프론트 abandon 호출이 누락된 케이스 — 탭 닫기·새로고침 등)</li>
 *   <li>WAITING_FOR_DEPOSIT + 가상계좌 입금기한 지남 → EXPIRED 전환
 *       (토스 PAYMENT_STATUS_CHANGED 웹훅 누락 보험)</li>
 * </ul>
 *
 * 인스턴스가 여러 대 떠 있을 경우 동일 행에 동시 접근할 수 있으나, abandoned는 DELETE 멱등이고
 * waiting expired는 markExpired idempotent라 충돌 없음.
 */
@Component
@RequiredArgsConstructor
public class FcPaymentCleanupScheduler {

    private static final Logger log = LoggerFactory.getLogger(FcPaymentCleanupScheduler.class);
    private static final int STALENESS_MINUTES = 15;

    private final FcPaymentService paymentService;

    /** 5분 간격 (애플리케이션 시작 1분 후 첫 실행). */
    @Scheduled(initialDelay = 60_000, fixedDelay = 5 * 60_000)
    public void cleanup() {
        try {
            FcPaymentService.CleanupResult r = paymentService.cleanupAbandoned(STALENESS_MINUTES);
            if (r.abandonedDeleted() > 0 || r.waitingExpired() > 0) {
                log.info("[Scheduler.cleanup] abandoned={} waitingExpired={}",
                        r.abandonedDeleted(), r.waitingExpired());
            }
        } catch (Exception e) {
            log.error("[Scheduler.cleanup] error: {}", e.toString(), e);
        }
    }
}
