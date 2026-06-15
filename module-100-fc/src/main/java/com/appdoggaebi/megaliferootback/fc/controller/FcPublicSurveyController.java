package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcSurveySubmitRequest;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcSurveyPublicMeta;
import com.appdoggaebi.megaliferootback.fc.service.FcSurveyService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * AI 사전 설문지 — 알림톡 진입(고객) 전용. 인증 없음 (permitAll).
 *
 * <p>GET  /api/v1/public/surveys/{token}   토큰 메타 (이름/만료/완료 여부)
 * <p>POST /api/v1/public/surveys/{token}   응답 제출
 *
 * <p>FcExceptionHandler 의 글로벌 응답 래퍼가 ResponseStatusException 을 자동으로 표준 포맷으로 변환.
 */
@RestController
@RequestMapping("/api/v1/public/surveys")
@RequiredArgsConstructor
public class FcPublicSurveyController {

    private final FcSurveyService service;

    @GetMapping("/{token}")
    public ResponseEntity<?> meta(@PathVariable String token) {
        FcSurveyPublicMeta meta = service.getPublicMeta(token);
        return ResponseEntity.ok(FcApiResponse.ok(meta));
    }

    @PostMapping("/{token}")
    public ResponseEntity<?> submit(@PathVariable String token,
                                    @RequestBody FcSurveySubmitRequest req) {
        service.submitPublic(token, req);
        return ResponseEntity.ok(FcApiResponse.ok(null));
    }
}
