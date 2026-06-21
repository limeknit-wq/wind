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
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcPaymentCartPrepareRequest;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcPaymentPointOnlyRequest;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcPaymentPrepareRequest;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCart;
import com.appdoggaebi.megaliferootback.fc.repository.FcCartQdslRepository;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcCartShortageInfo;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcPaymentPrepareResponse;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomer;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcEducationPurchase;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerQdslRepository;
import com.appdoggaebi.megaliferootback.fc.repository.FcEducationPurchaseQdslRepository;
import com.appdoggaebi.megaliferootback.rcproxy.education.external.RootCommonEducationClient;
import com.appdoggaebi.megaliferootback.rcproxy.education.external.dto.RcEducationProductDetail;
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
    private final RootCommonEducationClient educationClient;
    private final EmployeeCompanyResolver companyResolver;
    private final FcCartQdslRepository cartRepository;
    private final FcEducationPurchaseQdslRepository educationPurchaseRepository;
    private final FcSubscriptionService subscriptionService;

    /** 구독 플랜 정가 (변조 방지 — prepare 시 검증). [월결제, 연결제] (연결제 = 월 x10). */
    private static final java.util.Map<String, long[]> SUBSCRIPTION_PRICES = java.util.Map.of(
            "Basic", new long[]{49000L, 490000L},
            "Premium", new long[]{89000L, 890000L}
    );
    // JSR-310: LocalDate/LocalDateTime 직렬화 위해 시간 모듈 등록 (예약 데이터의 birthDate 등)
    private final ObjectMapper mapper = new ObjectMapper().findAndRegisterModules();

    /** 카트 결제 시 예약상품데이터 JSON 구조 (단일 상품 결제와 분리). DB / EDU 라인 모두 같은 record. */
    public record CartReservation(java.util.List<CartLineReservation> lines) {}
    public record CartLineReservation(
            String type,                  // DB_PURCHASE / EDU_PURCHASE
            Long cartLineId,
            int quantity,
            long unitPrice,
            // DB_PURCHASE 전용
            String productKey,            // DB slug
            String dbTypeCode,            // 차금차금db 등
            String campaignName,          // "차금차금 DB" 등
            String regionGroup,
            java.util.List<RcDbStoreItem> items,
            // EDU_PURCHASE 전용
            Long educationProductId,
            String educationTitle,
            Integer educationAccessDays
    ) {}

    /** prepare 시점 풀 예약 만료 (5분). 가상계좌면 confirm 시점에 입금기한으로 연장. */
    private static final int RESERVATION_PREPARE_MINUTES = 5;

    // ── prepare ────────────────────────────────────────────────────────────

    @Transactional
    public FcPaymentPrepareResponse prepare(String employeeCode, FcPaymentPrepareRequest req) {
        validatePrepare(req);

        // 포인트 사용 검증 — PURCHASE 계열에서만 허용, 잔액 확인
        Long pointsToUse = req.pointsToUse();
        if (pointsToUse != null && pointsToUse > 0) {
            if (!req.purpose().isPurchase() && req.purpose() != FcPaymentPurpose.SUBSCRIPTION) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                        "포인트 사용은 상품 구매/구독 결제에서만 가능합니다 (purpose=" + req.purpose() + ")");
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
        // EDU_PURCHASE — educationProductId 필수 + 중복구매 검증 + 메타 스냅샷
        // SUBSCRIPTION — plan(productSlug) + 결제주기(regionGroup) + 금액 검증
        String productSlug = req.productSlug();
        Integer quantity = req.quantity();
        String regionGroup = req.regionGroup();
        String reservedItemsJson = null;
        String companyName = null;
        if (req.purpose() == FcPaymentPurpose.SUBSCRIPTION) {
            // 구독 — plan + 결제주기 검증 + 금액 변조 방지 (plan→productSlug, cycle→regionGroup 운반)
            long[] prices = productSlug == null ? null : SUBSCRIPTION_PRICES.get(productSlug);
            if (prices == null) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "구독 플랜이 올바르지 않습니다 (plan=" + productSlug + ")");
            }
            boolean yearly = "연결제".equals(regionGroup);
            if (!yearly && !"월결제".equals(regionGroup)) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "결제주기가 올바르지 않습니다 (cycle=" + regionGroup + ")");
            }
            long expected = yearly ? prices[1] : prices[0];
            // 현금(amount) + 포인트(pointsToUse) 합이 정가와 일치해야 함 (부분 포인트 결제 지원)
            long cashPart = req.amount() == null ? 0 : req.amount();
            long pointPart = pointsToUse == null ? 0 : pointsToUse;
            if (cashPart + pointPart != expected) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                        "구독 금액이 정가와 다릅니다 (plan=" + productSlug + ", cycle=" + regionGroup
                                + ", 정가=" + expected + ", 현금=" + cashPart + ", 포인트=" + pointPart + ")");
            }
        } else if (req.purpose() == FcPaymentPurpose.EDU_PURCHASE) {
            reservedItemsJson = buildEduReservationJson(employeeCode, req.educationProductId());
        } else if (req.purpose() == FcPaymentPurpose.DB_PURCHASE) {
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
        if (p.getPurpose() == FcPaymentPurpose.SUBSCRIPTION) {
            // 포인트 사용분 차감 (부분/전액 포인트 결제). 토스 승인 후이므로 잔액 부족 시 롤백.
            Long pts = p.getPointsToUse();
            if (pts != null && pts > 0) {
                pointService.use(p.getEmployeeCode(), pts, p.getId(),
                        "구독 결제 포인트 사용 (" + p.getOrderId() + ")");
            }
            // 구독 활성화 — plan=productSlug, 결제주기=regionGroup (prepare 시 검증된 값)
            subscriptionService.activate(
                    p.getEmployeeCode(), p.getProductSlug(), p.getRegionGroup(), p.getOrderId());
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
            // EDU_PURCHASE 후처리 — FC_교육구매 INSERT (라이센스 발급)
            if (p.getPurpose() == FcPaymentPurpose.EDU_PURCHASE
                    && p.getReservedItemsJson() != null && !p.getReservedItemsJson().isBlank()) {
                applyEduPurchase(p);
            }
        }
    }

    /**
     * EDU_PURCHASE prepare 단계에서 부르는 헬퍼.
     * - educationProductId 필수
     * - 중복 구매 사전 검증 (UNIQUE 충돌 fail-fast)
     * - 카탈로그에서 제목/단가/수강기한 스냅샷 → CartLineReservation 1건으로 JSON 직렬화
     *   (cart 결제와 같은 record 사용 → applyPostPaid 에서 일관 처리)
     */
    private String buildEduReservationJson(String employeeCode, Long productId) {
        if (productId == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "EDU 구매는 educationProductId 필수");
        }
        if (educationPurchaseRepository.findByOwnerAndProduct(employeeCode, productId).isPresent()) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "이미 구매한 강의입니다");
        }
        RcEducationProductDetail prod;
        try { prod = educationClient.get(productId); }
        catch (Exception e) {
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY,
                    "교육 카탈로그 조회 실패 (id=" + productId + ")");
        }
        long unitPrice = effectivePrice(prod);
        CartLineReservation line = new CartLineReservation(
                "EDU_PURCHASE", null, 1, unitPrice,
                null, null, null, null, null,
                productId, prod.title(), prod.accessDays());
        try {
            return mapper.writeValueAsString(new CartReservation(java.util.List.of(line)));
        } catch (Exception e) {
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR,
                    "EDU 예약 직렬화 실패: " + e.getMessage());
        }
    }

    /** EDU_PURCHASE 후처리 — 예약 JSON 의 EDU 라인을 FC_교육구매 INSERT. UNIQUE 충돌은 warn 후 무시. */
    private void applyEduPurchase(FcPayment p) {
        try {
            CartReservation cart = mapper.readValue(p.getReservedItemsJson(), CartReservation.class);
            if (cart == null || cart.lines() == null) return;
            int inserted = 0, skipped = 0;
            for (CartLineReservation line : cart.lines()) {
                if (!"EDU_PURCHASE".equals(line.type()) || line.educationProductId() == null) continue;
                if (educationPurchaseRepository.findByOwnerAndProduct(p.getEmployeeCode(), line.educationProductId()).isPresent()) {
                    skipped++;
                    continue;
                }
                FcEducationPurchase purchase = FcEducationPurchase.create(
                        p.getEmployeeCode(),
                        line.educationProductId(),
                        line.educationTitle() == null ? "교육 강의" : line.educationTitle(),
                        line.unitPrice(),
                        line.educationAccessDays(),
                        p.getId());
                try { educationPurchaseRepository.save(purchase); inserted++; }
                catch (Exception e) {
                    log.warn("[Payment.applyEduPurchase] FC_교육구매 INSERT 실패 orderId={} productId={} : {}",
                            p.getOrderId(), line.educationProductId(), e.toString());
                }
            }
            log.info("[Payment.applyEduPurchase] orderId={} inserted={} skipped={}",
                    p.getOrderId(), inserted, skipped);
        } catch (Exception e) {
            log.error("[Payment.applyEduPurchase] JSON 파싱 실패 orderId={} : {}", p.getOrderId(), e.toString());
        }
    }

    /** DB_PURCHASE 후처리 — 풀 확정(purchase) + FC_고객 INSERT. 단일 상품 / 카트 결제 둘 다 처리. */
    private void applyDbPurchase(FcPayment p) {
        String json = p.getReservedItemsJson();
        if (json == null || json.isBlank()) return;
        String companyName = companyResolver.resolveCompanyName(p.getEmployeeCode());
        long totalSpent = p.getApprovedAmount() + (p.getPointsToUse() == null ? 0L : p.getPointsToUse());

        // productSlug == null 이면 카트 결제 (lines 묶음), 아니면 단일 상품 결제 (items array)
        if (p.getProductSlug() == null) {
            CartReservation cart;
            try {
                cart = mapper.readValue(json, CartReservation.class);
            } catch (Exception e) {
                log.error("[Payment.applyDbPurchase] cart JSON 파싱 실패 orderId={} : {}", p.getOrderId(), e.toString());
                return;
            }
            if (cart == null || cart.lines() == null || cart.lines().isEmpty()) return;
            int totalSuccess = 0, totalConflict = 0, eduInserted = 0;
            for (CartLineReservation line : cart.lines()) {
                if ("EDU_PURCHASE".equals(line.type())) {
                    // 교육 라인 — FC_교육구매 INSERT (root-common 호출 없음, 자체 라이센스)
                    FcEducationPurchase purchase = FcEducationPurchase.create(
                            p.getEmployeeCode(),
                            line.educationProductId(),
                            line.educationTitle() == null ? "교육 강의" : line.educationTitle(),
                            line.unitPrice(),
                            line.educationAccessDays(),
                            p.getId());
                    try {
                        educationPurchaseRepository.save(purchase);
                        eduInserted++;
                    } catch (Exception e) {
                        // UNIQUE 충돌 등 (이미 다른 결제로 들어온 경우) — 무시
                        log.warn("[Payment.applyDbPurchase] EDU FC_교육구매 INSERT 실패 orderId={} productId={} : {}",
                                p.getOrderId(), line.educationProductId(), e.toString());
                    }
                    continue;
                }

                // DB 라인 — 풀 purchase + FC_고객 INSERT
                if (line.items() == null || line.items().isEmpty()) continue;
                int n = line.items().size();
                long lineTotal = line.unitPrice() * line.quantity();
                long perUnit = lineTotal / n;
                long remainder = lineTotal - perUnit * n;
                for (int i = 0; i < n; i++) {
                    RcDbStoreItem lead = line.items().get(i);
                    long price = perUnit + (i == 0 ? remainder : 0L);
                    boolean ok = safePurchase(p, lead.id(), companyName, price);
                    if (!ok) { totalConflict++; continue; }
                    totalSuccess++;
                    insertCustomerFromLead(p.getEmployeeCode(), lead, line.dbTypeCode(), line.campaignName());
                }
            }
            log.info("[Payment.applyDbPurchase] CART orderId={} lines={} dbPurchased={} dbConflict={} eduInserted={} totalSpent={}",
                    p.getOrderId(), cart.lines().size(), totalSuccess, totalConflict, eduInserted, totalSpent);
            return;
        }

        // 단일 상품 결제 (legacy 호환)
        List<RcDbStoreItem> reservedItems;
        try {
            reservedItems = mapper.readValue(json, new TypeReference<List<RcDbStoreItem>>(){});
        } catch (Exception e) {
            log.error("[Payment.applyDbPurchase] items 파싱 실패 orderId={} : {}", p.getOrderId(), e.toString());
            return;
        }
        if (reservedItems == null || reservedItems.isEmpty()) return;
        int n = reservedItems.size();
        long perUnit = totalSpent / n;
        long remainder = totalSpent - perUnit * n;
        String campaignName = orderNameToCampaignName(p.getProductSlug());
        String dbTypeCode = slugToDbTypeCode(p.getProductSlug());
        int success = 0, conflict = 0;
        for (int i = 0; i < n; i++) {
            RcDbStoreItem leadInfo = reservedItems.get(i);
            long price = perUnit + (i == 0 ? remainder : 0L);
            boolean ok = safePurchase(p, leadInfo.id(), companyName, price);
            if (!ok) { conflict++; continue; }
            success++;
            insertCustomerFromLead(p.getEmployeeCode(), leadInfo, dbTypeCode, campaignName);
        }
        log.info("[Payment.applyDbPurchase] orderId={} slug={} reserved={} purchased={} conflict={}",
                p.getOrderId(), p.getProductSlug(), n, success, conflict);
    }

    private boolean safePurchase(FcPayment p, Long itemId, String companyName, long price) {
        try {
            return dbStoreClient.purchase(itemId, companyName, p.getEmployeeCode(), price);
        } catch (Exception e) {
            log.warn("[Payment.applyDbPurchase] purchase 실패 orderId={} itemId={} : {}",
                    p.getOrderId(), itemId, e.toString());
            return false;
        }
    }

    private void insertCustomerFromLead(String employeeCode, RcDbStoreItem lead, String dbTypeCode, String campaignName) {
        FcCustomer c = FcCustomer.createFromDbStore(
                employeeCode,
                lead.id(),
                campaignName,
                lead.name(),
                lead.phone(),
                lead.birthDate(),
                genderToKor(lead.gender()),
                lead.region(),
                dbTypeCode);
        customerRepository.save(c);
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

    // ── 카트 결제 prepare ──────────────────────────────────────────────

    /** 카트의 라인을 묶어 한 결제 record 로 prepare. 라인 부족 시 전체 롤백 + 409. */
    @Transactional
    public FcPaymentPrepareResponse prepareCart(String employeeCode, FcPaymentCartPrepareRequest req) {
        if (req.amount() == null || req.amount() < 100) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "amount 는 100원 이상");
        }
        if (req.orderName() == null || req.orderName().isBlank() || req.orderName().length() > 100) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "orderName 필수(≤100자)");
        }

        // 1) 카트 라인 로드 — 본인 라인만, lineIds 필터 또는 전체
        java.util.List<FcCart> lines = cartRepository.findAllByOwner(employeeCode);
        if (req.cartLineIds() != null && !req.cartLineIds().isEmpty()) {
            java.util.Set<Long> filter = new java.util.HashSet<>(req.cartLineIds());
            lines = lines.stream().filter(l -> filter.contains(l.getId())).toList();
        }
        if (lines.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "결제할 카트 라인이 없습니다");
        }
        // DB_PURCHASE + EDU_PURCHASE 지원
        for (FcCart l : lines) {
            if (!"DB_PURCHASE".equals(l.getProductType()) && !"EDU_PURCHASE".equals(l.getProductType())) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                        "지원하지 않는 상품 유형입니다 (라인 id=" + l.getId() + ", type=" + l.getProductType() + ")");
            }
        }

        // 2) 포인트 사용 검증
        Long pointsToUse = req.pointsToUse();
        if (pointsToUse != null && pointsToUse > 0) {
            long balance = pointService.getBalance(employeeCode).balance();
            if (balance < pointsToUse) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                        "포인트 잔액 부족 (보유: " + balance + ", 사용 요청: " + pointsToUse + ")");
            }
        } else {
            pointsToUse = null;
        }

        // 3) 자회사명 — 결제 시점 스냅샷
        String companyName = companyResolver.resolveCompanyName(employeeCode);

        // 4) 라인별 처리. DB 라인은 풀 reserve, EDU 라인은 중복 구매 검증.
        //    어느 라인이라도 부족/중복이면 잡힌 DB 라인 모두 release 후 409 + body 에 모든 문제 라인.
        java.util.List<CartLineReservation> reservedLines = new java.util.ArrayList<>(lines.size());
        java.util.List<FcCartShortageInfo> shortages = new java.util.ArrayList<>();
        java.util.List<String> eduDuplicates = new java.util.ArrayList<>();
        LocalDateTime expiry = LocalDateTime.now().plusMinutes(RESERVATION_PREPARE_MINUTES);
        try {
            for (FcCart l : lines) {
                if ("EDU_PURCHASE".equals(l.getProductType())) {
                    // 교육 라인 — 무한 라이센스라 reserve 불필요. UNIQUE(사원, 상품) 사전 검증만.
                    Long productId;
                    try { productId = Long.parseLong(l.getProductKey()); }
                    catch (NumberFormatException nfe) {
                        throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                                "교육 라인 productKey 가 숫자가 아님 (id=" + l.getId() + ")");
                    }
                    if (educationPurchaseRepository.findByOwnerAndProduct(employeeCode, productId).isPresent()) {
                        eduDuplicates.add(l.getProductKey());
                        continue;
                    }
                    RcEducationProductDetail prod;
                    try { prod = educationClient.get(productId); }
                    catch (Exception e) {
                        throw new ResponseStatusException(HttpStatus.BAD_GATEWAY,
                                "교육 카탈로그 조회 실패 (id=" + productId + ")");
                    }
                    long unitPrice = effectivePrice(prod);
                    reservedLines.add(new CartLineReservation(
                            "EDU_PURCHASE", l.getId(), 1, unitPrice,
                            null, null, null, null, null,
                            productId, prod.title(), prod.accessDays()));
                    continue;
                }

                // DB 라인 — 풀 reserve
                String slug = l.getProductKey();
                String dbTypeCode = slugToDbTypeCode(slug);
                String campaignName = slugToCampaignName(slug);
                long unitPrice = SLUG_UNIT_PRICE.getOrDefault(slug, 0L);
                RcDbStoreReserveResponse res = dbStoreClient.reserve(
                        dbTypeCode, l.getRegionGroup(), l.getQuantity(), companyName, employeeCode, expiry);
                int reservedCount = res == null ? 0 : res.reservedCount();
                if (reservedCount < l.getQuantity()) {
                    if (res != null && res.items() != null && !res.items().isEmpty()) {
                        java.util.List<Long> ids = res.items().stream().map(RcDbStoreItem::id).toList();
                        try { dbStoreClient.releaseReservation(ids, companyName, employeeCode); } catch (Exception ignore) {}
                    }
                    long available = dbStoreClient.stockCount(dbTypeCode, l.getRegionGroup());
                    shortages.add(new FcCartShortageInfo(l.getId(), slug, l.getRegionGroup(), l.getQuantity(), available));
                    continue;
                }
                reservedLines.add(new CartLineReservation(
                        "DB_PURCHASE", l.getId(), l.getQuantity(), unitPrice,
                        slug, dbTypeCode, campaignName, l.getRegionGroup(), res.items(),
                        null, null, null));
            }

            if (!shortages.isEmpty() || !eduDuplicates.isEmpty()) {
                // 이미 잡힌 DB 라인 모두 release (EDU 라인은 잡은 거 없음)
                for (CartLineReservation rl : reservedLines) {
                    if (!"DB_PURCHASE".equals(rl.type()) || rl.items() == null) continue;
                    java.util.List<Long> ids = rl.items().stream().map(RcDbStoreItem::id).toList();
                    try { dbStoreClient.releaseReservation(ids, companyName, employeeCode); } catch (Exception ignore) {}
                }
                String body;
                try {
                    body = mapper.writeValueAsString(java.util.Map.of(
                            "shortages", shortages,
                            "alreadyOwnedEducationKeys", eduDuplicates));
                } catch (Exception ignore) { body = "{}"; }
                throw new ResponseStatusException(HttpStatus.CONFLICT,
                        "결제 불가 — 재고 부족 또는 이미 구매한 교육 " + body);
            }

            // 5) FcPayment record + JSON 저장 (productSlug/quantity 는 null — cart 결제 식별자)
            String orderId = orderIdGenerator.generate();
            FcPayment payment = FcPayment.prepare(
                    orderId, employeeCode, FcPaymentPurpose.DB_PURCHASE,
                    req.orderName().trim(), req.amount(), pointsToUse,
                    null, null, null);
            CartReservation cart = new CartReservation(reservedLines);
            String json = mapper.writeValueAsString(cart);
            payment.attachReservedItems(json);
            paymentRepository.save(payment);

            log.info("[Payment.prepareCart] orderId={} employee={} amount={} pointsToUse={} lines={} company={}",
                    orderId, employeeCode, req.amount(), pointsToUse, reservedLines.size(), companyName);
            return new FcPaymentPrepareResponse(orderId, employeeCode, req.amount(), req.orderName().trim());
        } catch (ResponseStatusException rse) {
            throw rse;
        } catch (Exception e) {
            // 직렬화 실패 등 — 잡힌 라인 모두 release
            for (CartLineReservation rl : reservedLines) {
                java.util.List<Long> ids = rl.items().stream().map(RcDbStoreItem::id).toList();
                try { dbStoreClient.releaseReservation(ids, companyName, employeeCode); } catch (Exception ignore) {}
            }
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR,
                    "카트 결제 준비 실패: " + e.getMessage(), e);
        }
    }

    /** 교육 단가 — 할인가 우선, 없으면 정가. null/0 이면 0 (무료 강의). */
    private static long effectivePrice(RcEducationProductDetail prod) {
        if (prod == null) return 0L;
        if (prod.discountPrice() != null && prod.discountPrice() > 0) return prod.discountPrice();
        if (prod.originalPrice() != null) return prod.originalPrice();
        return 0L;
    }

    private static final java.util.Map<String, Long> SLUG_UNIT_PRICE = java.util.Map.of(
            "charge",       15000L,
            "megacare",     22000L,
            "daiku",        18500L,
            "refund",       11000L,
            "fingerprint",  13000L
    );

    private static String slugToCampaignName(String slug) {
        return switch (slug == null ? "" : slug) {
            case "charge" -> "차금차금 DB";
            case "megacare" -> "메가케어 DB";
            case "daiku" -> "다큐상조 DB";
            case "refund" -> "환급금 DB";
            case "fingerprint" -> "지문적성 DB";
            default -> "DB 스토어 상품";
        };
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

        // DB_PURCHASE 풀 예약 + JSON 저장 / EDU_PURCHASE 메타 스냅샷 (prepare 와 동일 로직)
        String productSlug = req.productSlug();
        Integer quantity = req.quantity();
        String reservedItemsJson = null;
        String companyName = null;
        if (req.purpose() == FcPaymentPurpose.SUBSCRIPTION) {
            // 100% 포인트 구독 — plan/cycle 검증 + totalPoints == 정가
            long[] prices = productSlug == null ? null : SUBSCRIPTION_PRICES.get(productSlug);
            if (prices == null) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "구독 플랜이 올바르지 않습니다 (plan=" + productSlug + ")");
            }
            boolean yearly = "연결제".equals(req.regionGroup());
            if (!yearly && !"월결제".equals(req.regionGroup())) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "결제주기가 올바르지 않습니다 (cycle=" + req.regionGroup() + ")");
            }
            long expected = yearly ? prices[1] : prices[0];
            if (req.totalPoints() != expected) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                        "구독 금액이 정가와 다릅니다 (정가=" + expected + ", 포인트=" + req.totalPoints() + ")");
            }
        } else if (req.purpose() == FcPaymentPurpose.EDU_PURCHASE) {
            reservedItemsJson = buildEduReservationJson(employeeCode, req.educationProductId());
        } else if (req.purpose() == FcPaymentPurpose.DB_PURCHASE) {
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

    // ── 카트 100% 포인트 결제 (토스 우회) ────────────────────────────────

    /**
     * 카트 라인을 묶어 100% 포인트로 즉시 결제. {@link #prepareCart}+{@link #payPointOnly} 결합.
     *
     * <p>잔액 ≥ totalPoints 일 때만 호출 가능. DB 풀 reserve / EDU 중복 검증은 카트 prepare 와 동일,
     * 토스 호출 없이 한 트랜잭션 안에서 markPaid + applyPostPaid 까지 끝낸다.
     *
     * <p>라인 부족/중복 시 동일 409 + body {@code {shortages, alreadyOwnedEducationKeys}}.
     */
    @Transactional
    public FcPaymentDetail payCartPointOnly(String employeeCode,
                                            com.appdoggaebi.megaliferootback.fc.domain.dto.FcPaymentCartPointOnlyRequest req) {
        if (req.totalPoints() == null || req.totalPoints() <= 0) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "totalPoints 필수(>0)");
        }
        if (req.orderName() == null || req.orderName().isBlank() || req.orderName().length() > 100) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "orderName 필수(≤100자)");
        }

        // 1) 카트 라인 로드
        java.util.List<FcCart> lines = cartRepository.findAllByOwner(employeeCode);
        if (req.cartLineIds() != null && !req.cartLineIds().isEmpty()) {
            java.util.Set<Long> filter = new java.util.HashSet<>(req.cartLineIds());
            lines = lines.stream().filter(l -> filter.contains(l.getId())).toList();
        }
        if (lines.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "결제할 카트 라인이 없습니다");
        }
        for (FcCart l : lines) {
            if (!"DB_PURCHASE".equals(l.getProductType()) && !"EDU_PURCHASE".equals(l.getProductType())) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                        "지원하지 않는 상품 유형입니다 (라인 id=" + l.getId() + ", type=" + l.getProductType() + ")");
            }
        }

        // 2) 포인트 잔액 검증 + 총액 일치 검증 (변조 차단)
        long balance = pointService.getBalance(employeeCode).balance();
        if (balance < req.totalPoints()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "포인트 잔액 부족 (보유: " + balance + ", 사용 요청: " + req.totalPoints() + ")");
        }

        // 3) 자회사명 — 결제 시점 스냅샷
        String companyName = companyResolver.resolveCompanyName(employeeCode);

        // 4) 라인별 reserve. shortages/duplicates 발견 시 전부 release 후 409 (prepareCart 와 동일)
        java.util.List<CartLineReservation> reservedLines = new java.util.ArrayList<>(lines.size());
        java.util.List<FcCartShortageInfo> shortages = new java.util.ArrayList<>();
        java.util.List<String> eduDuplicates = new java.util.ArrayList<>();
        LocalDateTime expiry = LocalDateTime.now().plusMinutes(RESERVATION_PREPARE_MINUTES);
        try {
            for (FcCart l : lines) {
                if ("EDU_PURCHASE".equals(l.getProductType())) {
                    Long productId;
                    try { productId = Long.parseLong(l.getProductKey()); }
                    catch (NumberFormatException nfe) {
                        throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                                "교육 라인 productKey 가 숫자가 아님 (id=" + l.getId() + ")");
                    }
                    if (educationPurchaseRepository.findByOwnerAndProduct(employeeCode, productId).isPresent()) {
                        eduDuplicates.add(l.getProductKey());
                        continue;
                    }
                    RcEducationProductDetail prod;
                    try { prod = educationClient.get(productId); }
                    catch (Exception e) {
                        throw new ResponseStatusException(HttpStatus.BAD_GATEWAY,
                                "교육 카탈로그 조회 실패 (id=" + productId + ")");
                    }
                    long unitPrice = effectivePrice(prod);
                    reservedLines.add(new CartLineReservation(
                            "EDU_PURCHASE", l.getId(), 1, unitPrice,
                            null, null, null, null, null,
                            productId, prod.title(), prod.accessDays()));
                    continue;
                }

                // DB 라인 — 풀 reserve
                String slug = l.getProductKey();
                String dbTypeCode = slugToDbTypeCode(slug);
                String campaignName = slugToCampaignName(slug);
                long unitPrice = SLUG_UNIT_PRICE.getOrDefault(slug, 0L);
                RcDbStoreReserveResponse res = dbStoreClient.reserve(
                        dbTypeCode, l.getRegionGroup(), l.getQuantity(), companyName, employeeCode, expiry);
                int reservedCount = res == null ? 0 : res.reservedCount();
                if (reservedCount < l.getQuantity()) {
                    if (res != null && res.items() != null && !res.items().isEmpty()) {
                        java.util.List<Long> ids = res.items().stream().map(RcDbStoreItem::id).toList();
                        try { dbStoreClient.releaseReservation(ids, companyName, employeeCode); } catch (Exception ignore) {}
                    }
                    long available = dbStoreClient.stockCount(dbTypeCode, l.getRegionGroup());
                    shortages.add(new FcCartShortageInfo(l.getId(), slug, l.getRegionGroup(), l.getQuantity(), available));
                    continue;
                }
                reservedLines.add(new CartLineReservation(
                        "DB_PURCHASE", l.getId(), l.getQuantity(), unitPrice,
                        slug, dbTypeCode, campaignName, l.getRegionGroup(), res.items(),
                        null, null, null));
            }

            if (!shortages.isEmpty() || !eduDuplicates.isEmpty()) {
                for (CartLineReservation rl : reservedLines) {
                    if (!"DB_PURCHASE".equals(rl.type()) || rl.items() == null) continue;
                    java.util.List<Long> ids = rl.items().stream().map(RcDbStoreItem::id).toList();
                    try { dbStoreClient.releaseReservation(ids, companyName, employeeCode); } catch (Exception ignore) {}
                }
                String body;
                try {
                    body = mapper.writeValueAsString(java.util.Map.of(
                            "shortages", shortages,
                            "alreadyOwnedEducationKeys", eduDuplicates));
                } catch (Exception ignore) { body = "{}"; }
                throw new ResponseStatusException(HttpStatus.CONFLICT,
                        "결제 불가 — 재고 부족 또는 이미 구매한 교육 " + body);
            }

            // 5) 총액 검증 — reservedLines 합산이 totalPoints 와 정확히 일치해야 함 (변조 차단)
            long computedTotal = 0L;
            for (CartLineReservation rl : reservedLines) {
                computedTotal += rl.unitPrice() * rl.quantity();
            }
            if (computedTotal != req.totalPoints()) {
                for (CartLineReservation rl : reservedLines) {
                    if (!"DB_PURCHASE".equals(rl.type()) || rl.items() == null) continue;
                    java.util.List<Long> ids = rl.items().stream().map(RcDbStoreItem::id).toList();
                    try { dbStoreClient.releaseReservation(ids, companyName, employeeCode); } catch (Exception ignore) {}
                }
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                        "총액 불일치 (서버 계산: " + computedTotal + ", 요청: " + req.totalPoints() + ")");
            }

            // 6) FcPayment record 생성 — 토스 우회 (amount=0, points=total) + markPaid 즉시
            String orderId = orderIdGenerator.generate();
            FcPayment payment = FcPayment.prepare(
                    orderId, employeeCode, FcPaymentPurpose.DB_PURCHASE,
                    req.orderName().trim(), 0L, req.totalPoints(),
                    null, null, null);
            CartReservation cart = new CartReservation(reservedLines);
            payment.attachReservedItems(mapper.writeValueAsString(cart));
            payment.markPaid("POINT_ONLY:" + orderId, FcPaymentMethod.POINT_ONLY,
                    0L, 0L, null, LocalDateTime.now(), null);
            paymentRepository.save(payment);

            // 7) 후처리 — 포인트 차감 + 풀 purchase + FC_고객/교육 INSERT
            applyPostPaid(payment);

            log.info("[Payment.payCartPointOnly] orderId={} employee={} points={} lines={} company={}",
                    orderId, employeeCode, req.totalPoints(), reservedLines.size(), companyName);
            return toDetail(payment);
        } catch (ResponseStatusException rse) {
            throw rse;
        } catch (Exception e) {
            // 직렬화 실패 등 — 잡힌 라인 모두 release
            for (CartLineReservation rl : reservedLines) {
                if (rl.items() == null) continue;
                java.util.List<Long> ids = rl.items().stream().map(RcDbStoreItem::id).toList();
                try { dbStoreClient.releaseReservation(ids, companyName, employeeCode); } catch (Exception ignore) {}
            }
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR,
                    "카트 포인트 결제 실패: " + e.getMessage(), e);
        }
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
            List<Long> ids = extractReservedItemIds(p.getReservedItemsJson(), p.getProductSlug() == null);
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
            List<Long> ids = extractReservedItemIds(p.getReservedItemsJson(), p.getProductSlug() == null);
            String company = companyResolver.resolveCompanyName(p.getEmployeeCode());
            int released = dbStoreClient.releaseReservation(ids, company, p.getEmployeeCode());
            log.info("[Payment.releaseDbReservation] orderId={} requested={} released={}",
                    p.getOrderId(), ids.size(), released);
        } catch (Exception e) {
            log.warn("[Payment.releaseDbReservation] failed orderId={} : {}", p.getOrderId(), e.toString());
        }
    }

    /** 카트(lines wrapping) 또는 단일(items array) JSON 양쪽에서 DB 풀 itemId 추출 (EDU 라인은 제외). */
    private List<Long> extractReservedItemIds(String json, boolean isCart) throws Exception {
        if (isCart) {
            CartReservation cart = mapper.readValue(json, CartReservation.class);
            return cart.lines().stream()
                    .filter(l -> "DB_PURCHASE".equals(l.type()) && l.items() != null)
                    .flatMap(l -> l.items().stream())
                    .map(RcDbStoreItem::id)
                    .toList();
        }
        List<RcDbStoreItem> items = mapper.readValue(json, new TypeReference<List<RcDbStoreItem>>(){});
        return items.stream().map(RcDbStoreItem::id).toList();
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
