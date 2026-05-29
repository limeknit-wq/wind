package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcFortuneDetail;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import com.appdoggaebi.megaliferootback.fc.service.FcFortuneService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * FC 오늘의 운세 REST. 본인 데이터만.
 *
 * <ul>
 *   <li>GET /api/v1/fc/fortune/today — 본인 오늘 운세. ready/pending/failed 상태별 응답.
 *       row 없으면 자동으로 PENDING INSERT + 비동기 Gemini 호출 트리거.</li>
 *   <li>POST /api/v1/fc/fortune/today/retry — failed 또는 stale pending 일 때 재호출. ready 면 그대로 반환.</li>
 * </ul>
 *
 * <p>프론트 폴링 정책: pending 응답 받으면 3초 간격 GET 재호출.
 */
@RestController
@RequestMapping("/api/v1/fc/fortune")
@RequiredArgsConstructor
public class FcFortuneController {

    private final FcFortuneService service;

    @GetMapping("/today")
    public Map<String, Object> getToday(@CurrentFcUser FcUserContext user) {
        FcFortuneDetail detail = service.getToday(user.getNoEmp());
        return FcApiResponse.ok(detail);
    }

    @PostMapping("/today/retry")
    public Map<String, Object> retry(@CurrentFcUser FcUserContext user) {
        FcFortuneDetail detail = service.retry(user.getNoEmp());
        return FcApiResponse.ok(detail);
    }
}
