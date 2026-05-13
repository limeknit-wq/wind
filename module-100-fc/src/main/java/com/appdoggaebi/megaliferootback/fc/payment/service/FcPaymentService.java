package com.appdoggaebi.megaliferootback.fc.payment.service;

import com.appdoggaebi.megaliferootback.fc.payment.client.TossApiException;
import com.appdoggaebi.megaliferootback.fc.payment.client.TossPaymentClient;
import com.appdoggaebi.megaliferootback.fc.payment.domain.FcPayment;
import com.appdoggaebi.megaliferootback.fc.payment.domain.FcPaymentMethod;
import com.appdoggaebi.megaliferootback.fc.payment.domain.FcPaymentPurpose;
import com.appdoggaebi.megaliferootback.fc.payment.domain.FcPaymentStatus;
import com.appdoggaebi.megaliferootback.fc.payment.dto.FcPaymentCancelRequest;
import com.appdoggaebi.megaliferootback.fc.payment.dto.FcPaymentConfirmRequest;
import com.appdoggaebi.megaliferootback.fc.payment.dto.FcPaymentDetail;
import com.appdoggaebi.megaliferootback.fc.payment.dto.FcPaymentListItem;
import com.appdoggaebi.megaliferootback.fc.payment.dto.FcPaymentPrepareRequest;
import com.appdoggaebi.megaliferootback.fc.payment.dto.FcPaymentPrepareResponse;
import com.appdoggaebi.megaliferootback.fc.payment.repository.FcPaymentRepository;
import com.appdoggaebi.megaliferootback.fc.point.service.FcPointService;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDateTime;
import java.time.OffsetDateTime;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * 결제 메인 서비스.
 *
 * 흐름:
 * 1. prepare(): orderId 생성 + FcPayment READY 저장 → 프론트가 위젯 호출
 * 2. confirm(): successUrl 콜백 → 토스 confirm 호출 → 상태/포인트 반영
 * 3. cancel(): 토스 cancel 호출 → 상태/포인트 환불
 *
 * 핵심 안전 장치:
 * - amount 변조 방지: prepare 시 저장한 requestedAmount vs confirm 시 amount 비교
 * - orderId 비관적 락: confirm/cancel 동시 호출 시 직렬화
 * - 토스 Idempotency-Key: orderId 그대로 사용 → 네트워크 타임아웃 재시도 안전
 * - 멱등 응답: 이미 DONE 상태에서 confirm 재호출 시 토스 호출 생략하고 기존 상태 반환
 */
@Service
@RequiredArgsConstructor
public class FcPaymentService {

    private static final Logger log = LoggerFactory.getLogger(FcPaymentService.class);
    private static final DateTimeFormatter DATETIME_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    private final FcPaymentRepository paymentRepository;
    private final TossPaymentClient tossClient;
    private final OrderIdGenerator orderIdGenerator;
    private final FcPointService pointService;
    private final ObjectMapper mapper = new ObjectMapper();

    // ── prepare ────────────────────────────────────────────────────────────

    @Transactional
    public FcPaymentPrepareResponse prepare(String employeeCode, FcPaymentPrepareRequest req) {
        validatePrepare(req);
        String orderId = orderIdGenerator.generate();
        FcPayment payment = FcPayment.prepare(
                orderId, employeeCode, req.purpose(),
                req.orderName().trim(), req.amount());
        paymentRepository.save(payment);
        log.info("[Payment.prepare] orderId={} employee={} amount={} purpose={}",
                orderId, employeeCode, req.amount(), req.purpose());
        return new FcPaymentPrepareResponse(orderId, employeeCode, req.amount(), req.orderName().trim());
    }

    // ── confirm ────────────────────────────────────────────────────────────

    @Transactional
    public FcPaymentDetail confirm(String employeeCode, FcPaymentConfirmRequest req) {
        if (req.paymentKey() == null || req.orderId() == null || req.amount() == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "paymentKey/orderId/amount 모두 필수");
        }
        FcPayment p = paymentRepository.findWithLockByOrderId(req.orderId())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "결제 정보가 없습니다"));
        if (!p.isOwnedBy(employeeCode)) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "본인 결제만 처리할 수 있습니다");
        }
        // 금액 변조 방지
        if (!p.getRequestedAmount().equals(req.amount())) {
            log.warn("[Payment.confirm] amount mismatch orderId={} requested={} received={}",
                    req.orderId(), p.getRequestedAmount(), req.amount());
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "결제 금액 불일치");
        }
        // 멱등: 이미 DONE/WAITING_FOR_DEPOSIT 이면 토스 호출 생략 (성공 응답 재반환)
        if (p.getStatus() == FcPaymentStatus.DONE || p.getStatus() == FcPaymentStatus.WAITING_FOR_DEPOSIT) {
            log.info("[Payment.confirm] already processed orderId={} status={}", req.orderId(), p.getStatus());
            return toDetail(p);
        }
        if (p.getStatus() != FcPaymentStatus.READY && p.getStatus() != FcPaymentStatus.IN_PROGRESS) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "현재 상태에서 승인할 수 없습니다: " + p.getStatus());
        }

        // 토스 confirm 호출 (Idempotency-Key = orderId)
        JsonNode resp;
        try {
            resp = tossClient.confirm(req.paymentKey(), req.orderId(), req.amount(), req.orderId());
        } catch (TossApiException tae) {
            // 토스 거절 → 결제 실패 기록 + 에러 전파
            p.markFailed(tae.code(), tae.getMessage());
            log.warn("[Payment.confirm] toss rejected orderId={} code={}", req.orderId(), tae.code());
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY, tae.code() + ": " + tae.getMessage(), tae);
        }

        String tossStatus = resp.path("status").asText(null);
        String methodRaw = resp.path("method").asText(null);
        FcPaymentMethod method = FcPaymentMethod.fromToss(methodRaw);
        long approvedAmount = resp.path("totalAmount").asLong(req.amount());
        long balance = resp.path("balanceAmount").asLong(approvedAmount);
        String secret = resp.path("secret").isMissingNode() ? null : resp.path("secret").asText(null);
        LocalDateTime approvedAt = parseDateTime(resp.path("approvedAt").asText(null));
        String rawJson = serialize(resp);

        if ("DONE".equals(tossStatus)) {
            p.markPaid(req.paymentKey(), method, approvedAmount, balance, secret,
                    approvedAt == null ? LocalDateTime.now() : approvedAt, rawJson);
            applyPostPaid(p);
        } else if ("WAITING_FOR_DEPOSIT".equals(tossStatus)) {
            JsonNode va = resp.path("virtualAccount");
            String bankCode = va.path("bankCode").asText(null);
            String accountNumber = va.path("accountNumber").asText(null);
            String depositorName = va.path("customerName").asText(null);
            LocalDateTime dueDate = parseDateTime(va.path("dueDate").asText(null));
            p.markWaitingDeposit(req.paymentKey(), approvedAmount, secret,
                    bankCode, accountNumber, depositorName, dueDate, rawJson);
        } else {
            // 예외 상태 (ABORTED 등) — 실패 처리
            p.markFailed(tossStatus == null ? "UNKNOWN_STATUS" : tossStatus,
                    "토스 응답 status=" + tossStatus);
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY,
                    "예상치 못한 토스 응답 상태: " + tossStatus);
        }

        log.info("[Payment.confirm] OK orderId={} status={} method={} amount={}",
                req.orderId(), p.getStatus(), method, approvedAmount);
        return toDetail(p);
    }

    /** confirm 후 후처리 — 포인트 충전 등 목적별 분기. */
    private void applyPostPaid(FcPayment p) {
        if (p.getPurpose() == FcPaymentPurpose.POINT_CHARGE) {
            pointService.charge(p.getEmployeeCode(), p.getApprovedAmount(), p.getId(),
                    "포인트 충전 (" + p.getOrderId() + ")");
        }
        // PURCHASE 는 추후 — 주문 활성화 로직
    }

    // ── fail (사용자가 결제창에서 실패/취소했을 때 프론트가 호출) ──────────

    @Transactional
    public void recordFail(String employeeCode, String orderId, String code, String message) {
        paymentRepository.findByOrderId(orderId).ifPresent(p -> {
            if (!p.isOwnedBy(employeeCode)) return;
            if (p.getStatus() == FcPaymentStatus.DONE || p.getStatus() == FcPaymentStatus.WAITING_FOR_DEPOSIT) return;
            p.markFailed(code, message);
            log.info("[Payment.fail] orderId={} code={}", orderId, code);
        });
    }

    // ── cancel ─────────────────────────────────────────────────────────────

    @Transactional
    public FcPaymentDetail cancel(String employeeCode, String orderId, FcPaymentCancelRequest req) {
        FcPayment p = paymentRepository.findWithLockByOrderId(orderId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "결제 정보가 없습니다"));
        if (!p.isOwnedBy(employeeCode)) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "본인 결제만 취소할 수 있습니다");
        }
        if (p.getPaymentKey() == null) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "승인되지 않은 결제는 취소할 수 없습니다");
        }
        if (p.getStatus() == FcPaymentStatus.CANCELED || p.getStatus() == FcPaymentStatus.EXPIRED) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "이미 취소되었거나 만료된 결제입니다");
        }

        Map<String, String> refundAccount = null;
        if (req.refundReceiveAccount() != null) {
            refundAccount = new HashMap<>();
            refundAccount.put("bank", req.refundReceiveAccount().bank());
            refundAccount.put("accountNumber", req.refundReceiveAccount().accountNumber());
            refundAccount.put("holderName", req.refundReceiveAccount().holderName());
        }
        Long beforeBalance = p.getBalanceAmount();
        JsonNode resp;
        try {
            resp = tossClient.cancel(p.getPaymentKey(),
                    req.cancelReason() == null ? "사용자 요청" : req.cancelReason(),
                    req.cancelAmount(), refundAccount,
                    p.getOrderId() + "-c-" + System.currentTimeMillis());
        } catch (TossApiException tae) {
            log.warn("[Payment.cancel] toss rejected orderId={} code={}", orderId, tae.code());
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY, tae.code() + ": " + tae.getMessage(), tae);
        }

        long newBalance = resp.path("balanceAmount").asLong(0L);
        p.markCanceled(newBalance);

        // 포인트 충전 결제는 환불 — 충전된 금액만큼 회수
        if (p.getPurpose() == FcPaymentPurpose.POINT_CHARGE) {
            long refundAmount = (beforeBalance == null ? p.getApprovedAmount() : beforeBalance) - newBalance;
            if (refundAmount > 0) {
                pointService.refund(p.getEmployeeCode(), refundAmount, p.getId(),
                        "결제 취소 환불 (" + p.getOrderId() + ")");
            }
        }
        log.info("[Payment.cancel] OK orderId={} balanceAfter={}", orderId, newBalance);
        return toDetail(p);
    }

    // ── 조회 ───────────────────────────────────────────────────────────────

    @Transactional(readOnly = true)
    public FcPaymentDetail getDetail(String employeeCode, String orderId) {
        FcPayment p = paymentRepository.findByOrderId(orderId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "결제 정보가 없습니다"));
        if (!p.isOwnedBy(employeeCode)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "결제 정보가 없습니다");
        }
        return toDetail(p);
    }

    @Transactional(readOnly = true)
    public Page<FcPaymentListItem> list(String employeeCode, FcPaymentPurpose purpose,
                                        FcPaymentStatus status, Pageable pageable) {
        Specification<FcPayment> spec = Specification.where(FcPaymentSpecifications.ownedBy(employeeCode))
                .and(FcPaymentSpecifications.purposeEquals(purpose))
                .and(FcPaymentSpecifications.statusEquals(status));
        // 최신순 정렬 — pageable 의 sort 보장
        Pageable sorted = pageable.getSort().isUnsorted()
                ? org.springframework.data.domain.PageRequest.of(pageable.getPageNumber(), pageable.getPageSize(),
                        Sort.by(Sort.Direction.DESC, "id"))
                : pageable;
        return paymentRepository.findAll(spec, sorted).map(this::toListItem);
    }

    // ── 헬퍼 ──────────────────────────────────────────────────────────────

    private FcPaymentDetail toDetail(FcPayment p) {
        FcPaymentDetail.VirtualAccount va = null;
        if (p.getMethod() == FcPaymentMethod.VIRTUAL_ACCOUNT && p.getVirtualAccountNumber() != null) {
            va = new FcPaymentDetail.VirtualAccount(
                    p.getVirtualBankCode(), p.getVirtualAccountNumber(),
                    p.getVirtualDepositorName(), formatDt(p.getVirtualDueDate()));
        }
        return new FcPaymentDetail(
                p.getId(), p.getOrderId(), p.getPaymentKey(),
                p.getPurpose() == null ? null : p.getPurpose().name(),
                p.getMethod() == null ? null : p.getMethod().name(),
                p.getOrderName(), p.getRequestedAmount(), p.getApprovedAmount(), p.getBalanceAmount(),
                p.getStatus().name(),
                formatDt(p.getRequestedAt()), formatDt(p.getApprovedAt()),
                p.getFailureCode(), p.getFailureMessage(), va);
    }

    private FcPaymentListItem toListItem(FcPayment p) {
        return new FcPaymentListItem(
                p.getId(), p.getOrderId(),
                p.getPurpose() == null ? null : p.getPurpose().name(),
                p.getMethod() == null ? null : p.getMethod().name(),
                p.getOrderName(), p.getRequestedAmount(), p.getApprovedAmount(),
                p.getStatus().name(), formatDt(p.getRequestedAt()), formatDt(p.getApprovedAt()));
    }

    private void validatePrepare(FcPaymentPrepareRequest req) {
        if (req.purpose() == null) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "purpose 필수");
        if (req.amount() == null || req.amount() < 100) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "amount 는 100원 이상 정수여야 합니다");
        }
        if (req.orderName() == null || req.orderName().isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "orderName 필수");
        }
        if (req.orderName().length() > 100) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "orderName 은 100자 이하");
        }
    }

    private String formatDt(LocalDateTime dt) {
        return dt == null ? null : DATETIME_FMT.format(dt);
    }

    private LocalDateTime parseDateTime(String iso) {
        if (iso == null || iso.isBlank()) return null;
        try {
            return OffsetDateTime.parse(iso).toLocalDateTime();
        } catch (Exception e) {
            try { return LocalDateTime.parse(iso); } catch (Exception ignore) { return null; }
        }
    }

    private String serialize(JsonNode node) {
        try { return mapper.writeValueAsString(node); }
        catch (Exception e) { return null; }
    }
}
