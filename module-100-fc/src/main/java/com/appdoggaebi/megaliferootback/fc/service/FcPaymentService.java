package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.external.TossApiException;
import com.appdoggaebi.megaliferootback.fc.external.TossPaymentClient;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcPayment;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcPaymentMethod;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcPaymentPurpose;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcPaymentStatus;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcPaymentCancelRequest;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcPaymentConfirmRequest;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcPaymentDetail;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcPaymentListItem;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcPaymentPointOnlyRequest;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcPaymentPrepareRequest;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcPaymentPrepareResponse;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomer;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerQdslRepository;
import com.appdoggaebi.megaliferootback.fc.repository.FcPaymentQdslRepository;
import com.appdoggaebi.megaliferootback.fc.service.FcPointService;
import com.appdoggaebi.megaliferootback.fc.service.EmployeeCompanyResolver;
import com.appdoggaebi.megaliferootback.rcproxy.dbstore.external.RootCommonDbStoreClient;
import com.appdoggaebi.megaliferootback.rcproxy.dbstore.external.dto.RcDbStoreItem;
import com.appdoggaebi.megaliferootback.rcproxy.dbstore.external.dto.RcDbStoreReserveResponse;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDateTime;
import java.time.OffsetDateTime;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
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

    private final FcPaymentQdslRepository paymentRepository;
    private final TossPaymentClient tossClient;
    private final OrderIdGenerator orderIdGenerator;
    private final FcPointService pointService;
    private final FcCustomerQdslRepository customerRepository;
    private final RootCommonDbStoreClient dbStoreClient;
    private final EmployeeCompanyResolver companyResolver;
    // JSR-310: LocalDate/LocalDateTime 직렬화 위해 시간 모듈 등록 (예약 데이터의 birthDate 등)
    private final ObjectMapper mapper = new ObjectMapper().findAndRegisterModules();

    /** prepare 시점 풀 예약 만료 (5분). 가상계좌면 confirm 시점에 입금기한으로 연장. */
    private static final int RESERVATION_PREPARE_MINUTES = 5;

    // ── prepare ────────────────────────────────────────────────────────────

    @Transactional
    public FcPaymentPrepareResponse prepare(String employeeCode, FcPaymentPrepareRequest req) {
        validatePrepare(req);

        // 포인트 사용 검증 — PURCHASE 계열에서만 허용, 잔액 확인
        Long pointsToUse = req.pointsToUse();
        if (pointsToUse != null && pointsToUse > 0) {
            if (!req.purpose().isPurchase()) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                        "포인트 사용은 상품 구매 결제에서만 가능합니다 (purpose=" + req.purpose() + ")");
            }
            long balance = pointService.getBalance(employeeCode).balance();
            if (balance < pointsToUse) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                        "포인트 잔액 부족 (보유: " + balance + ", 사용 요청: " + pointsToUse + ")");
            }
        } else {
            pointsToUse = null;
        }

        // DB_PURCHASE — 상품슬러그 + 수량 필수 + 풀 예약
        String productSlug = req.productSlug();
        Integer quantity = req.quantity();
        String regionGroup = req.regionGroup();
        String reservedItemsJson = null;
        String companyName = null;
        if (req.purpose() == FcPaymentPurpose.DB_PURCHASE) {
            if (productSlug == null || productSlug.isBlank()) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "DB 구매는 productSlug 필수");
            }
            if (quantity == null || quantity <= 0) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "DB 구매는 quantity 필수(>0)");
            }
            // 자회사명 — 결제 시점 스냅샷
            companyName = companyResolver.resolveCompanyName(employeeCode);
            // 풀 N건 예약 (FIFO + 지역 prefix). 부족하면 reservedCount < quantity 로 거절.
            String dbTypeCode = slugToDbTypeCode(productSlug);
            LocalDateTime expiry = LocalDateTime.now().plusMinutes(RESERVATION_PREPARE_MINUTES);
            RcDbStoreReserveResponse res = dbStoreClient.reserve(
                    dbTypeCode, regionGroup, quantity, companyName, employeeCode, expiry);
            int reservedCount = res == null ? 0 : res.reservedCount();
            if (reservedCount < quantity) {
                // 부분 예약된 분은 풀에 그대로 두지 않고 즉시 해제
                if (res != null && res.items() != null && !res.items().isEmpty()) {
                    List<Long> ids = res.items().stream().map(RcDbStoreItem::id).toList();
                    try { dbStoreClient.releaseReservation(ids, companyName, employeeCode); } catch (Exception ignore) {}
                }
                throw new ResponseStatusException(HttpStatus.CONFLICT,
                        "DB 재고 부족 (요청: " + quantity + ", 예약 가능: " + reservedCount + ")");
            }
            try {
                reservedItemsJson = mapper.writeValueAsString(res.items());
            } catch (Exception e) {
                // 직렬화 실패 — 예약 해제 후 거절
                try {
                    List<Long> ids = res.items().stream().map(RcDbStoreItem::id).toList();
                    dbStoreClient.releaseReservation(ids, companyName, employeeCode);
                } catch (Exception ignore) {}
                throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR,
                        "예약 결과 직렬화 실패: " + e.getMessage());
            }
        }

        String orderId = orderIdGenerator.generate();
        FcPayment payment = FcPayment.prepare(
                orderId, employeeCode, req.purpose(),
                req.orderName().trim(), req.amount(), pointsToUse, productSlug, quantity, regionGroup);
        if (reservedItemsJson != null) payment.attachReservedItems(reservedItemsJson);
        paymentRepository.save(payment);
        log.info("[Payment.prepare] orderId={} employee={} amount={} pointsToUse={} purpose={} product={} qty={} region={} company={}",
                orderId, employeeCode, req.amount(), pointsToUse, req.purpose(), productSlug, quantity, regionGroup, companyName);
        return new FcPaymentPrepareResponse(orderId, employeeCode, req.amount(), req.orderName().trim());
    }

    /** 상품 슬러그 → root-common-back DB유형코드 (한글). */
    private static String slugToDbTypeCode(String slug) {
        return switch (slug) {
            case "charge" -> "차금차금db";
            case "megacare" -> "메가케어db";
            case "daiku" -> "다큐상조db";
            case "refund" -> "환급금db";
            case "fingerprint" -> "지문적성db";
            default -> "기타db";
        };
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
            // 가상계좌 — DB_PURCHASE 예약 만료를 입금기한까지 연장 (입금 안 되면 만료되어 풀 복귀)
            if (p.getPurpose() == FcPaymentPurpose.DB_PURCHASE && dueDate != null) {
                extendDbReservation(p, dueDate);
            }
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

    /** confirm 후 후처리 — 포인트 충전·사용 등 목적별 분기. */
    private void applyPostPaid(FcPayment p) {
        if (p.getPurpose() == FcPaymentPurpose.POINT_CHARGE) {
            pointService.charge(p.getEmployeeCode(), p.getApprovedAmount(), p.getId(),
                    "포인트 충전 (" + p.getOrderId() + ")");
            return;
        }
        if (p.getPurpose() != null && p.getPurpose().isPurchase()) {
            // PURCHASE 계열 — 사용 포인트 차감 (잔액 부족 시 IllegalStateException → 토스는 이미 승인된 상태이므로 트랜잭션 롤백)
            Long pointsToUse = p.getPointsToUse();
            if (pointsToUse != null && pointsToUse > 0) {
                pointService.use(p.getEmployeeCode(), pointsToUse, p.getId(),
                        "상품 결제 포인트 사용 (" + p.getOrderId() + ")");
            }
            // DB 스토어 구매 — 예약된 풀 lead 데이터로 root-common-back 구매 확정 + FC_고객 INSERT
            if (p.getPurpose() == FcPaymentPurpose.DB_PURCHASE
                    && p.getReservedItemsJson() != null && !p.getReservedItemsJson().isBlank()) {
                applyDbPurchase(p);
            }
            // EDU_PURCHASE 후처리(수강권 발급)는 향후 작업
        }
    }

    /** DB_PURCHASE 후처리 — 풀 확정(purchase) + FC_고객 INSERT. */
    private void applyDbPurchase(FcPayment p) {
        List<RcDbStoreItem> reservedItems;
        try {
            reservedItems = mapper.readValue(p.getReservedItemsJson(), new TypeReference<List<RcDbStoreItem>>(){});
        } catch (Exception e) {
            log.error("[Payment.applyDbPurchase] reservedItems 파싱 실패 orderId={} : {}", p.getOrderId(), e.toString());
            return;
        }
        if (reservedItems == null || reservedItems.isEmpty()) return;

        // 회사명은 prepare 시점 스냅샷 — 재추출하지 않고 예약 응답에 들어있는 buyerCompanyCode 가 비어있을 수 있으니
        // 결제 시점에 다시 한 번 resolve (스냅샷 안정성). prepare 와 같은 사원이라 결과 동일해야 함.
        String companyName = companyResolver.resolveCompanyName(p.getEmployeeCode());

        // 건당 가격 = 총액(현금 + 포인트) / 수량. 정수 나머지는 첫 행에 +1 (오차 방지)
        long totalSpent = p.getApprovedAmount() + (p.getPointsToUse() == null ? 0L : p.getPointsToUse());
        int n = reservedItems.size();
        long perUnit = totalSpent / n;
        long remainder = totalSpent - perUnit * n;

        String campaignName = orderNameToCampaignName(p.getProductSlug());
        String dbTypeCode = slugToDbTypeCode(p.getProductSlug());

        int success = 0, conflict = 0;
        for (int i = 0; i < n; i++) {
            RcDbStoreItem leadInfo = reservedItems.get(i);
            long price = perUnit + (i == 0 ? remainder : 0L);
            // root-common-back 확정 (R→T). 이미 팔린 경우(예약 만료 후 다른 회사가 가져감 등) 건너뜀.
            boolean ok = false;
            try {
                ok = dbStoreClient.purchase(leadInfo.id(), companyName, p.getEmployeeCode(), price);
            } catch (Exception e) {
                log.warn("[Payment.applyDbPurchase] purchase 실패 orderId={} itemId={} : {}",
                        p.getOrderId(), leadInfo.id(), e.toString());
            }
            if (!ok) { conflict++; continue; }
            success++;
            // FC_고객 INSERT — 풀의 실제 lead 데이터 사용
            FcCustomer c = FcCustomer.createFromDbStore(
                    p.getEmployeeCode(),
                    leadInfo.id(),
                    campaignName,
                    leadInfo.name(),
                    leadInfo.phone(),
                    leadInfo.birthDate(),
                    genderToKor(leadInfo.gender()),
                    leadInfo.region(),
                    dbTypeCode);
            customerRepository.save(c);
        }
        log.info("[Payment.applyDbPurchase] orderId={} slug={} reserved={} purchased={} conflict={}",
                p.getOrderId(), p.getProductSlug(), n, success, conflict);
    }

    private static String orderNameToCampaignName(String slug) {
        return switch (slug == null ? "" : slug) {
            case "charge" -> "차금차금 DB";
            case "megacare" -> "메가케어 DB";
            case "daiku" -> "다큐상조 DB";
            case "refund" -> "환급금 DB";
            case "fingerprint" -> "지문적성 DB";
            default -> "DB 스토어 상품";
        };
    }

    /** root-common-back 성별 코드(MALE/FEMALE/null) → FC_고객 성별(남성/여성/null). */
    private static String genderToKor(String code) {
        if ("MALE".equalsIgnoreCase(code)) return "남성";
        if ("FEMALE".equalsIgnoreCase(code)) return "여성";
        return null;
    }

    // ── point-only (100% 포인트 결제, 토스 우회) ──────────────────────────

    /**
     * 잔액 ≥ totalPoints 일 때만 호출 가능한 즉시 결제.
     * 토스 호출 없이: prepare 단계와 confirm 단계를 한 트랜잭션으로 합쳐서 처리.
     * - DB_PURCHASE: 풀 reserve + purchase 까지 즉시
     * - POINT_CHARGE 는 허용 안 함 (의미 없음)
     */
    @Transactional
    public FcPaymentDetail payPointOnly(String employeeCode, FcPaymentPointOnlyRequest req) {
        if (req.purpose() == null || req.purpose() == FcPaymentPurpose.POINT_CHARGE) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "100% 포인트 결제는 상품 구매에서만 가능합니다 (purpose=" + req.purpose() + ")");
        }
        if (req.totalPoints() == null || req.totalPoints() <= 0) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "totalPoints 필수(>0)");
        }
        if (req.orderName() == null || req.orderName().isBlank() || req.orderName().length() > 100) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "orderName 필수(≤100자)");
        }
        long balance = pointService.getBalance(employeeCode).balance();
        if (balance < req.totalPoints()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "포인트 잔액 부족 (보유: " + balance + ", 사용 요청: " + req.totalPoints() + ")");
        }

        // DB_PURCHASE 풀 예약 + JSON 저장 (prepare 와 동일 로직)
        String productSlug = req.productSlug();
        Integer quantity = req.quantity();
        String reservedItemsJson = null;
        String companyName = null;
        if (req.purpose() == FcPaymentPurpose.DB_PURCHASE) {
            if (productSlug == null || productSlug.isBlank()) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "DB 구매는 productSlug 필수");
            }
            if (quantity == null || quantity <= 0) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "DB 구매는 quantity 필수(>0)");
            }
            companyName = companyResolver.resolveCompanyName(employeeCode);
            String dbTypeCode = slugToDbTypeCode(productSlug);
            LocalDateTime expiry = LocalDateTime.now().plusMinutes(RESERVATION_PREPARE_MINUTES);
            RcDbStoreReserveResponse res = dbStoreClient.reserve(
                    dbTypeCode, req.regionGroup(), quantity, companyName, employeeCode, expiry);
            int reservedCount = res == null ? 0 : res.reservedCount();
            if (reservedCount < quantity) {
                if (res != null && res.items() != null && !res.items().isEmpty()) {
                    List<Long> ids = res.items().stream().map(RcDbStoreItem::id).toList();
                    try { dbStoreClient.releaseReservation(ids, companyName, employeeCode); } catch (Exception ignore) {}
                }
                throw new ResponseStatusException(HttpStatus.CONFLICT,
                        "DB 재고 부족 (요청: " + quantity + ", 예약 가능: " + reservedCount + ")");
            }
            try {
                reservedItemsJson = mapper.writeValueAsString(res.items());
            } catch (Exception e) {
                try {
                    List<Long> ids = res.items().stream().map(RcDbStoreItem::id).toList();
                    dbStoreClient.releaseReservation(ids, companyName, employeeCode);
                } catch (Exception ignore) {}
                throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR,
                        "예약 결과 직렬화 실패: " + e.getMessage());
            }
        }

        // FcPayment record — requestedAmount/approvedAmount = 0 (현금 결제 없음), pointsToUse = totalPoints
        String orderId = orderIdGenerator.generate();
        FcPayment payment = FcPayment.prepare(
                orderId, employeeCode, req.purpose(),
                req.orderName().trim(), 0L, req.totalPoints(),
                productSlug, quantity, req.regionGroup());
        if (reservedItemsJson != null) payment.attachReservedItems(reservedItemsJson);
        // 토스 우회 — 즉시 DONE + POINT_ONLY method
        payment.markPaid("POINT_ONLY:" + orderId, FcPaymentMethod.POINT_ONLY,
                0L, 0L, null, LocalDateTime.now(), null);
        paymentRepository.save(payment);

        // 후처리 — pointService.use + 풀 purchase + FC_고객 INSERT
        applyPostPaid(payment);

        log.info("[Payment.payPointOnly] orderId={} employee={} points={} purpose={} slug={} qty={}",
                orderId, employeeCode, req.totalPoints(), req.purpose(), productSlug, quantity);
        return toDetail(payment);
    }

    // ── abandon (사용자가 결제창을 진입 전/중에 닫음 — 토스에 결제 기록 없음) ──────────

    /**
     * 결제 흔적 삭제. paymentKey NULL + READY 인 경우만 허용.
     * 토스 측에 기록이 없으므로 우리 DB 만 정리하면 끝.
     * 호출 케이스: 프론트 {@code requestPayment()} catch 에서 사용자 결제창 닫음 감지 시.
     */
    @Transactional
    public void abandon(String employeeCode, String orderId) {
        FcPayment p = paymentRepository.findWithLockByOrderId(orderId).orElse(null);
        if (p == null) return; // 멱등 — 이미 없으면 정상
        if (!p.isOwnedBy(employeeCode)) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "본인 결제만 삭제할 수 있습니다");
        }
        if (p.getStatus() != FcPaymentStatus.READY || p.getPaymentKey() != null) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "삭제 가능한 상태가 아닙니다 (status=" + p.getStatus() + ", paymentKey=" + (p.getPaymentKey() != null) + ")");
        }
        // DB_PURCHASE 예약 해제 (best-effort — 실패해도 결제 삭제는 진행, 스케줄러가 만료 시 해제)
        releaseDbReservation(p);
        paymentRepository.delete(p);
        log.info("[Payment.abandon] deleted orderId={} employee={}", orderId, employeeCode);
    }

    private void extendDbReservation(FcPayment p, LocalDateTime newExpiry) {
        if (p.getReservedItemsJson() == null || p.getReservedItemsJson().isBlank()) return;
        try {
            List<RcDbStoreItem> items = mapper.readValue(p.getReservedItemsJson(), new TypeReference<List<RcDbStoreItem>>(){});
            List<Long> ids = items.stream().map(RcDbStoreItem::id).toList();
            String company = companyResolver.resolveCompanyName(p.getEmployeeCode());
            int extended = dbStoreClient.extendReservation(ids, company, p.getEmployeeCode(), newExpiry);
            log.info("[Payment.extendDbReservation] orderId={} requested={} extended={} until={}",
                    p.getOrderId(), ids.size(), extended, newExpiry);
        } catch (Exception e) {
            log.warn("[Payment.extendDbReservation] failed orderId={} : {}", p.getOrderId(), e.toString());
        }
    }

    private void releaseDbReservation(FcPayment p) {
        if (p.getPurpose() != FcPaymentPurpose.DB_PURCHASE) return;
        if (p.getReservedItemsJson() == null || p.getReservedItemsJson().isBlank()) return;
        try {
            List<RcDbStoreItem> items = mapper.readValue(p.getReservedItemsJson(), new TypeReference<List<RcDbStoreItem>>(){});
            List<Long> ids = items.stream().map(RcDbStoreItem::id).toList();
            String company = companyResolver.resolveCompanyName(p.getEmployeeCode());
            int released = dbStoreClient.releaseReservation(ids, company, p.getEmployeeCode());
            log.info("[Payment.releaseDbReservation] orderId={} requested={} released={}",
                    p.getOrderId(), ids.size(), released);
        } catch (Exception e) {
            log.warn("[Payment.releaseDbReservation] failed orderId={} : {}", p.getOrderId(), e.toString());
        }
    }

    // ── cleanup (스케줄러용) ────────────────────────────────────────────────

    /**
     * 정기 청소:
     * 1) READY + paymentKey NULL + 등록일시 {@code stalenessMinutes}분 이상 경과 → DELETE
     *    (사용자가 결제창 닫는 즉시 abandon 호출하지만, 탭 닫기·새로고침으로 누락된 케이스 보험)
     * 2) WAITING_FOR_DEPOSIT + 가상계좌 입금기한 지남 → EXPIRED 전환
     *    (토스 PAYMENT_STATUS_CHANGED 웹훅 누락 보험)
     */
    @Transactional
    public CleanupResult cleanupAbandoned(int stalenessMinutes) {
        LocalDateTime now = LocalDateTime.now();
        LocalDateTime threshold = now.minusMinutes(stalenessMinutes);

        List<FcPayment> abandoned = paymentRepository.findAbandonedReady(threshold);
        for (FcPayment p : abandoned) paymentRepository.delete(p);

        List<FcPayment> expired = paymentRepository.findExpiredWaiting(now);
        for (FcPayment p : expired) p.markExpired();

        if (!abandoned.isEmpty() || !expired.isEmpty()) {
            log.info("[Payment.cleanup] abandoned deleted={} waiting expired={}", abandoned.size(), expired.size());
        }
        return new CleanupResult(abandoned.size(), expired.size());
    }

    public record CleanupResult(int abandonedDeleted, int waitingExpired) {}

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
        // 정책: 포인트 충전 결제만 취소 가능. DB/교육 구매는 구매 즉시 고객 데이터·수강권이 노출되므로 환불 금지.
        if (p.getPurpose() != FcPaymentPurpose.POINT_CHARGE) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "포인트 충전 결제만 취소할 수 있습니다 (목적=" + p.getPurpose() + ")");
        }
        // 잔액 검증 — 충전된 포인트 회수 가능해야 취소 허용.
        // (예: 10만 충전 → 5만 사용 → 잔액 5만, 회수 필요 10만 → 불가)
        Long refundCandidate = p.getBalanceAmount() == null ? p.getApprovedAmount() : p.getBalanceAmount();
        long currentBalance = pointService.getBalance(employeeCode).balance();
        if (refundCandidate != null && currentBalance < refundCandidate) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "사용한 포인트가 있어 취소할 수 없습니다 (보유: " + currentBalance + " P, 회수 필요: " + refundCandidate + " P)");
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
        long cashCanceled = (beforeBalance == null ? p.getApprovedAmount() : beforeBalance) - newBalance;
        boolean fullCancel = newBalance <= 0;
        p.markCanceled(newBalance);

        if (p.getPurpose() == FcPaymentPurpose.POINT_CHARGE) {
            // 포인트 충전 결제 — 충전된 금액만큼 잔액에서 회수
            if (cashCanceled > 0) {
                pointService.refund(p.getEmployeeCode(), cashCanceled, p.getId(),
                        "결제 취소 환불 (" + p.getOrderId() + ")");
            }
        } else if (p.getPurpose() != null && p.getPurpose().isPurchase()) {
            // 상품 구매 결제 — 사용했던 포인트 복원 (전체 취소일 때만; 부분 취소는 정책 정해질 때까지 보류)
            Long pointsUsed = p.getPointsToUse();
            if (fullCancel && pointsUsed != null && pointsUsed > 0) {
                pointService.restore(p.getEmployeeCode(), pointsUsed, p.getId(),
                        "상품 결제 취소 포인트 복원 (" + p.getOrderId() + ")");
            }
        }
        log.info("[Payment.cancel] OK orderId={} balanceAfter={} cashCanceled={} fullCancel={}",
                orderId, newBalance, cashCanceled, fullCancel);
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
        // 정렬은 Qdsl 내부에서 ID DESC 고정
        return paymentRepository.search(employeeCode, purpose, status, pageable).map(this::toListItem);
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
                p.getPointsToUse(),
                p.getProductSlug(), p.getQuantity(),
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
                p.getPointsToUse(),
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
