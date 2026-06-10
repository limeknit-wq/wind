package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcFaxClaim;
import com.appdoggaebi.megaliferootback.fc.external.PopbillFaxClient;
import com.appdoggaebi.megaliferootback.fc.repository.FcFaxClaimQdslRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 팩스 전송이력 중 "전송중" 상태로 멈춰있는 행을 polling 으로 복구.
 *
 * <p>webhook 정상 케이스는 즉시 상태 갱신되므로 이 스케줄러는 안 탐. 다만:
 * <ul>
 *   <li>webhook 자체 timeout (베타 재기동 시점에 호출이 옴 등)</li>
 *   <li>팝빌 webhook 재시도 4회 모두 실패</li>
 *   <li>네트워크 일시 장애</li>
 * </ul>
 * 위 케이스 보강용 backup.
 *
 * <p>정책:
 * <ul>
 *   <li>5분 ~ 24시간 사이의 "전송중" row 만 처리</li>
 *   <li>한 번에 최대 50건 (팝빌 spam 방지)</li>
 *   <li>3분 간격 실행</li>
 *   <li>24시간 이상 된 행은 manual review — 자동 갱신 안 함</li>
 * </ul>
 */
@Component
@RequiredArgsConstructor
@Slf4j
public class FcFaxClaimStaleScheduler {

    private static final int SCAN_BATCH_LIMIT = 50;
    private static final long OLDER_THAN_MINUTES = 5;
    private static final long NEWER_THAN_HOURS = 24;

    private final FcFaxClaimQdslRepository repository;
    private final PopbillFaxClient popbillFaxClient;

    /** 3분 간격 — 부팅 직후 1분 후 첫 실행 */
    @Scheduled(initialDelay = 60_000, fixedDelay = 3 * 60_000)
    @Transactional
    public void sweepStale() {
        LocalDateTime now = LocalDateTime.now();
        LocalDateTime olderThan = now.minusMinutes(OLDER_THAN_MINUTES);
        LocalDateTime newerThan = now.minusHours(NEWER_THAN_HOURS);

        List<FcFaxClaim> stale = repository.findStaleSending(olderThan, newerThan, SCAN_BATCH_LIMIT);
        if (stale.isEmpty()) return;

        log.info("[fax-claim-stale] {} rows in 전송중 (5분~24h) — polling getResult", stale.size());

        int success = 0, failed = 0, pending = 0, error = 0;
        for (FcFaxClaim claim : stale) {
            try {
                PopbillFaxClient.Status status = popbillFaxClient.getResult(claim.getExternalId());
                switch (status) {
                    case SUCCESS -> {
                        claim.markSuccess(null);
                        repository.save(claim);
                        success++;
                    }
                    case FAILED -> {
                        claim.markFailed("팝빌 polling 응답 실패 (webhook 미수신 또는 timeout)");
                        repository.save(claim);
                        failed++;
                    }
                    default -> pending++;  // PENDING — 다음 사이클에 재확인
                }
            } catch (Exception e) {
                log.warn("[fax-claim-stale] polling 실패 id={} receiptNum={} reason={}",
                        claim.getId(), claim.getExternalId(), e.getMessage());
                error++;
            }
        }
        log.info("[fax-claim-stale] sweep 완료 — success={} failed={} pending={} error={}",
                success, failed, pending, error);
    }
}
