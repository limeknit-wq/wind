package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcProfileUpdateRequest;
import com.appdoggaebi.megaliferootback.fc.security.CurrentEmployeeCode;
import com.appdoggaebi.megaliferootback.fc.service.FcProfileService;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * 본인 프로필 — /api/v1/fc/me.
 *
 * 인증: @CurrentEmployeeCode 로 JWT 에서 사원코드 추출. 본인 데이터만 접근.
 */
@RestController
@RequestMapping("/api/v1/fc/me")
public class FcProfileController {

    private final FcProfileService service;

    public FcProfileController(FcProfileService service) {
        this.service = service;
    }

    /** 본인 프로필 조회. */
    @GetMapping
    public Map<String, Object> getMe(@CurrentEmployeeCode String employeeCode) {
        return FcApiResponse.ok(service.getProfile(employeeCode));
    }

    /** 본인 프로필 수정 — 이름/이메일/휴대폰/생년월일 (1차). */
    @PutMapping("/profile")
    public Map<String, Object> updateProfile(@CurrentEmployeeCode String employeeCode,
                                             @RequestBody FcProfileUpdateRequest req) {
        return FcApiResponse.ok(service.updateProfile(employeeCode, req));
    }
}
