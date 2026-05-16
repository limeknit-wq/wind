package com.appdoggaebi.megaliferootback.auth.sms.controller;

import com.appdoggaebi.megaliferootback.auth.sms.dto.SmsRequest;
import com.appdoggaebi.megaliferootback.auth.sms.service.PhoneVerificationService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.LinkedHashMap;
import java.util.Map;

/**
 * 휴대폰 SMS 인증 REST API.
 *
 * 회원가입 등 본인확인이 필요한 화면에서 호출. 인증 불필요(permitAll).
 *
 * 응답 래퍼:  { result: boolean, message: string }
 * (FC 모듈의 FcApiResponse 와 동일 패턴, app 모듈 자체 구현)
 */
@RestController
@RequestMapping("/api/v1/auth/sms")
public class PhoneVerificationController {

    private final PhoneVerificationService service;

    public PhoneVerificationController(PhoneVerificationService service) {
        this.service = service;
    }

    /** 인증번호 발송. 1분 내 재발송 시 429. */
    @PostMapping("/send")
    public ResponseEntity<Map<String, Object>> send(@RequestBody SmsRequest req) {
        if (req == null || req.getPhoneNo() == null || req.getPhoneNo().isBlank()) {
            return ResponseEntity.badRequest().body(error("휴대폰 번호가 필요합니다."));
        }
        service.sendCode(req.getPhoneNo());
        return ResponseEntity.ok(ok("인증번호가 발송되었습니다."));
    }

    /** 인증번호 검증. 통과 시 200, 불일치 400, 만료 410. */
    @PostMapping("/verify")
    public ResponseEntity<Map<String, Object>> verify(@RequestBody SmsRequest req) {
        if (req == null || req.getPhoneNo() == null || req.getCode() == null) {
            return ResponseEntity.badRequest().body(error("휴대폰 번호와 인증번호가 필요합니다."));
        }
        service.verifyCode(req.getPhoneNo(), req.getCode());
        return ResponseEntity.ok(ok("본인 확인이 완료되었습니다."));
    }

    // ── 응답 래퍼 (app 모듈은 FcApiResponse 미사용) ────────────────────

    private Map<String, Object> ok(String msg) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("result", true);
        m.put("message", msg);
        return m;
    }

    private Map<String, Object> error(String msg) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("result", false);
        m.put("message", msg);
        return m;
    }
}
