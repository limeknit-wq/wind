package com.appdoggaebi.megaliferootback.fc.payment.service;

import com.appdoggaebi.megaliferootback.fc.payment.domain.FcPayment;
import com.appdoggaebi.megaliferootback.fc.payment.domain.FcPaymentPurpose;
import com.appdoggaebi.megaliferootback.fc.payment.domain.FcPaymentStatus;
import com.appdoggaebi.megaliferootback.fc.payment.domain.FcWebhookHistory;
import com.appdoggaebi.megaliferootback.fc.payment.repository.FcPaymentRepository;
import com.appdoggaebi.megaliferootback.fc.payment.repository.FcWebhookHistoryRepository;
import com.appdoggaebi.megaliferootback.fc.point.domain.FcPointLedgerType;
import com.appdoggaebi.megaliferootback.fc.point.repository.FcPointLedgerRepository;
import com.appdoggaebi.megaliferootback.fc.point.service.FcPointService;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.time.OffsetDateTime;
import java.util.Optional;

/**
 * 토스 웹훅 수신 처리 서비스.
 *
 * 지원 이벤트:
 * - DEPOSIT_CALLBACK: 가상계좌 입금/입금취소 알림 — {@code secret} 비교로 검증
 * - PAYMENT_STATUS_CHANGED: 결제 상태 변경 일반 — data.status 동기화
 *
 * 멱등 처리:
 * 1) 헤더 transmission-id 가 FC_웹훅_수신이력 에 이미 있으면 즉시 OK (중복 수신)
 * 2) 동일 결제건에 CHARGE 원장이 이미 있으면 포인트 추가 적립 안 함
 *
 * 응답 정책: 검증/처리 실패해도 200 반환 권장(토스 재시도 7회 폭주 방지),
 * 단 서명 불일치 같은 명백한 위변조는 401.
 */
@Service
@RequiredArgsConstructor
public class FcTossWebhookService {

    private static final Logger log = LoggerFactory.getLogger(FcTossWebhookService.class);

    private final FcPaymentRepository paymentRepository;
    private final FcWebhookHistoryRepository historyRepository;
    private final FcPointService pointService;
    private final FcPointLedgerRepository ledgerRepository;
    private final ObjectMapper mapper = new ObjectMapper();

    /**
     * 웹훅 처리. 결과 enum 으로 반환 (컨트롤러에서 HTTP 상태 분기).
     */
    @Transactional
    public Result handle(String transmissionId, String rawBody) {
        if (transmissionId == null || transmissionId.isBlank()) {
            log.warn("[Webhook] missing transmission-id");
            return Result.BAD_REQUEST;
        }
        // 1) 멱등 — UNIQUE 제약 활용
        if (historyRepository.existsByTransmissionId(transmissionId)) {
            log.info("[Webhook] duplicate transmissionId={}", transmissionId);
            return Result.OK;
        }

        JsonNode body;
        try {
            body = mapper.readTree(rawBody == null ? "{}" : rawBody);
        } catch (Exception e) {
            persistHistory(transmissionId, null, null, rawBody, "ERROR");
            log.warn("[Webhook] body parse fail transmissionId={}", transmissionId);
            return Result.OK; // 토스 재시도 막기 위해 200
        }

        // eventType 추론 — DEPOSIT_CALLBACK 은 eventType 없이 secret+orderId 톱레벨로 옴
        String eventType = body.path("eventType").asText(null);
        if (eventType == null && body.hasNonNull("secret") && body.hasNonNull("orderId")) {
            eventType = "DEPOSIT_CALLBACK";
        }
        String orderId = extractOrderId(body, eventType);

        Result result;
        try {
            result = switch (eventType == null ? "UNKNOWN" : eventType) {
                case "DEPOSIT_CALLBACK" -> handleDepositCallback(body, orderId);
                case "PAYMENT_STATUS_CHANGED" -> handlePaymentStatusChanged(body, orderId);
                case "CANCEL_STATUS_CHANGED" -> handleCancelStatusChanged(body, orderId);
                default -> {
                    log.info("[Webhook] unsupported event={} transmissionId={}", eventType, transmissionId);
                    yield Result.OK;
                }
            };
        } catch (Exception e) {
            log.error("[Webhook] handler error transmissionId={} event={} : {}", transmissionId, eventType, e.toString(), e);
            persistHistory(transmissionId, eventType, orderId, rawBody, "ERROR");
            return Result.OK;
        }

        persistHistory(transmissionId, eventType, orderId, rawBody,
                result == Result.UNAUTHORIZED ? "INVALID_SECRET" : "OK");
        return result;
    }

    // ── DEPOSIT_CALLBACK ────────────────────────────────────────────────

    private Result handleDepositCallback(JsonNode body, String orderId) {
        String secret = body.path("secret").asText(null);
        String status = body.path("status").asText(null);
        if (orderId == null || secret == null) {
            log.warn("[Webhook.DEPOSIT_CALLBACK] missing orderId/secret");
            return Result.OK;
        }
        Optional<FcPayment> opt = paymentRepository.findByOrderId(orderId);
        if (opt.isEmpty()) {
            log.warn("[Webhook.DEPOSIT_CALLBACK] payment not found orderId={}", orderId);
            return Result.OK;
        }
        FcPayment p = opt.get();
        if (p.getSecret() == null || !p.getSecret().equals(secret)) {
            log.warn("[Webhook.DEPOSIT_CALLBACK] secret mismatch orderId={}", orderId);
            return Result.UNAUTHORIZED;
        }

        if ("DONE".equals(status)) {
            // 이미 처리된 경우 (이중 수신) 추가 적립 방지
            if (p.getPurpose() == FcPaymentPurpose.POINT_CHARGE
                    && !ledgerRepository.existsByPaymentIdAndType(p.getId(), FcPointLedgerType.CHARGE)) {
                pointService.charge(p.getEmployeeCode(), p.getApprovedAmount(), p.getId(),
                        "가상계좌 입금완료 (" + orderId + ")");
            }
            p.markDepositCompleted(LocalDateTime.now());
            log.info("[Webhook.DEPOSIT_CALLBACK] DONE orderId={}", orderId);
        } else if ("CANCELED".equals(status) || "PARTIAL_CANCELED".equals(status)) {
            // 입금 취소 — 잔액 환불은 cancel 흐름과 일관성 위해 별도 PAYMENT_STATUS_CHANGED 에서 처리
            p.syncStatus(FcPaymentStatus.fromTossOrNull(status));
            log.info("[Webhook.DEPOSIT_CALLBACK] cancel orderId={} status={}", orderId, status);
        }
        return Result.OK;
    }

    // ── PAYMENT_STATUS_CHANGED ──────────────────────────────────────────

    private Result handlePaymentStatusChanged(JsonNode body, String orderId) {
        if (orderId == null) {
            log.warn("[Webhook.PAYMENT_STATUS_CHANGED] missing orderId");
            return Result.OK;
        }
        Optional<FcPayment> opt = paymentRepository.findByOrderId(orderId);
        if (opt.isEmpty()) {
            log.warn("[Webhook.PAYMENT_STATUS_CHANGED] payment not found orderId={}", orderId);
            return Result.OK;
        }
        FcPayment p = opt.get();
        JsonNode data = body.path("data");
        String newStatus = data.path("status").asText(null);
        FcPaymentStatus mapped = FcPaymentStatus.fromTossOrNull(newStatus);
        if (mapped == null) return Result.OK;

        // 가상계좌 입금완료를 PAYMENT_STATUS_CHANGED 로만 받은 경우 — 충전 누락 방지
        if (mapped == FcPaymentStatus.DONE
                && p.getPurpose() == FcPaymentPurpose.POINT_CHARGE
                && !ledgerRepository.existsByPaymentIdAndType(p.getId(), FcPointLedgerType.CHARGE)) {
            pointService.charge(p.getEmployeeCode(), p.getApprovedAmount(), p.getId(),
                    "결제 상태변경 입금완료 (" + orderId + ")");
            p.markDepositCompleted(parseDateTime(data.path("approvedAt").asText(null)));
        } else {
            p.syncStatus(mapped);
        }
        log.info("[Webhook.PAYMENT_STATUS_CHANGED] orderId={} status={}", orderId, newStatus);
        return Result.OK;
    }

    // ── CANCEL_STATUS_CHANGED ──────────────────────────────────────────

    private Result handleCancelStatusChanged(JsonNode body, String orderId) {
        // 현재는 PAYMENT_STATUS_CHANGED 로 충분히 동기화됨. 로깅만.
        log.info("[Webhook.CANCEL_STATUS_CHANGED] orderId={}", orderId);
        return Result.OK;
    }

    // ── 헬퍼 ──────────────────────────────────────────────────────────

    private String extractOrderId(JsonNode body, String eventType) {
        if ("DEPOSIT_CALLBACK".equals(eventType)) return body.path("orderId").asText(null);
        if (body.path("data").has("orderId")) return body.path("data").path("orderId").asText(null);
        if (body.has("orderId")) return body.path("orderId").asText(null);
        return null;
    }

    private void persistHistory(String transmissionId, String eventType, String orderId,
                                String body, String result) {
        try {
            historyRepository.save(FcWebhookHistory.of(transmissionId, eventType, orderId, body, result));
        } catch (DataIntegrityViolationException e) {
            // 동시 중복 수신 — UNIQUE 충돌은 정상 (다른 트랜잭션이 먼저 INSERT)
            log.info("[Webhook] history duplicate transmissionId={}", transmissionId);
        }
    }

    private LocalDateTime parseDateTime(String iso) {
        if (iso == null || iso.isBlank()) return LocalDateTime.now();
        try { return OffsetDateTime.parse(iso).toLocalDateTime(); }
        catch (Exception e) {
            try { return LocalDateTime.parse(iso); } catch (Exception ignore) { return LocalDateTime.now(); }
        }
    }

    public enum Result { OK, UNAUTHORIZED, BAD_REQUEST }
}
