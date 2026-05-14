package com.appdoggaebi.megaliferootback.fc.payment.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.payment.domain.FcPaymentPurpose;
import com.appdoggaebi.megaliferootback.fc.payment.domain.FcPaymentStatus;
import com.appdoggaebi.megaliferootback.fc.payment.dto.FcPaymentCancelRequest;
import com.appdoggaebi.megaliferootback.fc.payment.dto.FcPaymentConfirmRequest;
import com.appdoggaebi.megaliferootback.fc.payment.dto.FcPaymentDetail;
import com.appdoggaebi.megaliferootback.fc.payment.dto.FcPaymentListItem;
import com.appdoggaebi.megaliferootback.fc.payment.dto.FcPaymentPrepareRequest;
import com.appdoggaebi.megaliferootback.fc.payment.dto.FcPaymentPrepareResponse;
import com.appdoggaebi.megaliferootback.fc.payment.service.FcPaymentService;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * FC 결제 REST 컨트롤러. 모두 본인 결제만 접근/조작 가능.
 *
 * 흐름:
 *   prepare → (토스 위젯) → success → confirm → (가상계좌면 입금) → 웹훅 → 포인트 적립
 */
@RestController
@RequestMapping("/api/v1/fc/payments")
@RequiredArgsConstructor
public class FcPaymentController {

    private final FcPaymentService paymentService;

    /** 결제 준비 — orderId 생성 및 금액 보관. */
    @PostMapping("/prepare")
    public Map<String, Object> prepare(@CurrentFcUser FcUserContext user,
                                       @RequestBody FcPaymentPrepareRequest req) {
        FcPaymentPrepareResponse res = paymentService.prepare(user.getNoEmp(), req);
        return FcApiResponse.ok(res);
    }

    /** 결제 승인 — 프론트 PaymentSuccess 페이지에서 호출. */
    @PostMapping("/confirm")
    public Map<String, Object> confirm(@CurrentFcUser FcUserContext user,
                                       @RequestBody FcPaymentConfirmRequest req) {
        FcPaymentDetail detail = paymentService.confirm(user.getNoEmp(), req);
        return FcApiResponse.ok(detail);
    }

    /** 결제 실패 콜백 기록 — 프론트 PaymentFail 페이지에서 호출. */
    @PostMapping("/fail")
    public Map<String, Object> recordFail(@CurrentFcUser FcUserContext user,
                                          @RequestParam String orderId,
                                          @RequestParam(required = false) String code,
                                          @RequestParam(required = false) String message) {
        paymentService.recordFail(user.getNoEmp(), orderId, code, message);
        return FcApiResponse.ok(null);
    }

    /** 결제 취소. */
    @PostMapping("/{orderId}/cancel")
    public Map<String, Object> cancel(@CurrentFcUser FcUserContext user,
                                      @PathVariable String orderId,
                                      @RequestBody FcPaymentCancelRequest req) {
        FcPaymentDetail detail = paymentService.cancel(user.getNoEmp(), orderId, req);
        return FcApiResponse.ok(detail);
    }

    /** 결제 단건 조회. */
    @GetMapping("/{orderId}")
    public Map<String, Object> getDetail(@CurrentFcUser FcUserContext user,
                                         @PathVariable String orderId) {
        return FcApiResponse.ok(paymentService.getDetail(user.getNoEmp(), orderId));
    }

    /** 결제 이력 (페이지네이션). */
    @GetMapping
    public Map<String, Object> list(@CurrentFcUser FcUserContext user,
                                    @RequestParam(required = false) FcPaymentPurpose purpose,
                                    @RequestParam(required = false) FcPaymentStatus status,
                                    @RequestParam(defaultValue = "0") int page,
                                    @RequestParam(defaultValue = "20") int size) {
        PageRequest pageable = PageRequest.of(page, Math.min(Math.max(size, 1), 100),
                Sort.by(Sort.Direction.DESC, "id"));
        Page<FcPaymentListItem> result = paymentService.list(user.getNoEmp(), purpose, status, pageable);
        return FcApiResponse.page(result);
    }
}
