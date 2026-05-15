package com.appdoggaebi.megaliferootback.fc.payment.controller;

import com.appdoggaebi.megaliferootback.fc.payment.service.FcTossWebhookService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * 토스페이먼츠 웹훅 수신 엔드포인트.
 *
 * 토스 개발자센터 → 웹훅 등록 URL:
 *   - 베타: https://api.sbt-root.com/api/v1/fc/webhooks/tosspayments  (운영 도메인 도달 시)
 *   - 로컬 테스트: ngrok 으로 8080 노출 후 ngrok URL 등록
 *
 * 응답 정책: 토스는 10초 내 200 응답 기대. 처리 에러도 200으로 회신해서 재시도 7회 폭주 방지.
 * 단, 명백한 위변조(secret 불일치)는 401 — 토스가 재시도하더라도 본 서비스는 무시.
 */
@RestController
@RequestMapping("/api/v1/fc/webhooks")
@RequiredArgsConstructor
public class FcTossWebhookController {

    private final FcTossWebhookService webhookService;

    @PostMapping(value = "/tosspayments", consumes = MediaType.APPLICATION_JSON_VALUE)
    public ResponseEntity<Void> receive(
            @RequestHeader(value = "tosspayments-webhook-transmission-id", required = false) String transmissionId,
            @RequestBody String rawBody) {
        FcTossWebhookService.Result result = webhookService.handle(transmissionId, rawBody);
        return switch (result) {
            case OK -> ResponseEntity.ok().build();
            case UNAUTHORIZED -> ResponseEntity.status(HttpStatus.UNAUTHORIZED).build();
            case BAD_REQUEST -> ResponseEntity.badRequest().build();
        };
    }
}
