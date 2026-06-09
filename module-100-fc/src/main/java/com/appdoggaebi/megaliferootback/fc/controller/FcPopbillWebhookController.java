package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.service.FcPopbillWebhookService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpHeaders;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.LinkedHashMap;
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
            @RequestHeader HttpHeaders headers,
            @RequestBody(required = false) Map<String, Object> payload
    ) {
        // ★ 첫 호출 진단용 — 팝빌이 API KEY 를 어떤 헤더로 보내는지 확인.
        //   key 명이 확정되면 verifyApiKey 와 함께 정리 가능.
        log.info("[popbill-webhook] === HEADERS ===");
        Map<String, String> redacted = new LinkedHashMap<>();
        headers.forEach((name, values) -> {
            String joined = String.join(",", values);
            // 노출 우려 헤더는 길이만 노출
            String low = name.toLowerCase();
            if (low.contains("key") || low.contains("authorization") || low.contains("token") || low.contains("secret")) {
                redacted.put(name, "[len=" + joined.length() + "] " + (joined.length() > 8 ? joined.substring(0, 4) + "..." + joined.substring(joined.length() - 4) : joined));
            } else {
                redacted.put(name, joined);
            }
        });
        redacted.forEach((k, v) -> log.info("  {}: {}", k, v));
        log.info("[popbill-webhook] === PAYLOAD ===");
        log.info("  {}", payload);

        // 빈 payload 는 팝빌의 콜백 URL 유효성 검증 호출로 간주 — 인증 우회하고 성공 응답.
        if (payload == null || payload.isEmpty()) {
            log.info("[popbill-webhook] 빈 payload — 검증 호출로 간주, OK 반환");
            return ResponseEntity.ok(Map.of("result", "OK"));
        }

        // 데이터 있는 호출에만 API KEY 검증. 후보 헤더 모두 확인 (대소문자 무관).
        String apiKey = firstNonBlank(
                headers.getFirst("X-API-Key"),
                headers.getFirst("x-api-key"),
                stripBearer(headers.getFirst(HttpHeaders.AUTHORIZATION)),
                headers.getFirst("X-Popbill-Token"),
                headers.getFirst("X-Popbill-Signature")
        );
        service.verifyApiKey(apiKey);
        service.handleFaxResult(payload);
        // 팝빌 webhook 성공 응답 포맷 (docs): JSON {"result":"OK"} 또는 String "OK".
        // 이 값과 일치하지 않으면 팝빌이 webhook 실패로 분류 후 최대 4회 재시도.
        return ResponseEntity.ok(Map.of("result", "OK"));
    }

    private static String firstNonBlank(String... values) {
        for (String v : values) {
            if (v != null && !v.isBlank()) return v.trim();
        }
        return null;
    }

    private static String stripBearer(String value) {
        if (value == null) return null;
        String trimmed = value.trim();
        if (trimmed.regionMatches(true, 0, "Bearer ", 0, 7)) {
            return trimmed.substring(7).trim();
        }
        return trimmed;
    }
}
