package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.service.FcPopbillWebhookService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * 팝빌 webhook 콜백 수신.
 *
 * <p>인증: {@code X-API-Key} 헤더 = `fc.popbill.webhook-key`.
 * JWT 인증 우회를 위해 별도 컨트롤러로 분리.
 *
 * <pre>
 * POST /api/v1/fc/popbill/webhook/fax    팩스 전송 결과 콜백
 * </pre>
 *
 * <p>팝빌은 webhook 응답이 200 OK 가 아니면 재시도. 잘못된 페이로드도 200 으로 응답하고
 * 내부적으로는 무시 (서비스 레벨에서 처리).
 */
@RestController
@RequestMapping("/api/v1/fc/popbill/webhook")
@RequiredArgsConstructor
@Slf4j
public class FcPopbillWebhookController {

    private final FcPopbillWebhookService service;

    @PostMapping("/fax")
    public ResponseEntity<?> faxResult(
            @RequestHeader(value = "X-API-Key", required = false) String apiKey,
            @RequestBody Map<String, Object> payload
    ) {
        log.info("[popbill-webhook] fax result received — payload keys={}", payload == null ? "null" : payload.keySet());
        service.verifyApiKey(apiKey);
        if (payload != null && !payload.isEmpty()) {
            service.handleFaxResult(payload);
        }
        return ResponseEntity.ok(Map.of("result", true));
    }
}
