package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcMatchDetail;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import com.appdoggaebi.megaliferootback.fc.service.FcMatchService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * FC 영업궁합 REST. 본인 데이터만.
 *
 * <ul>
 *   <li>GET /api/v1/fc/match/today — 본인 오늘 매칭. 없으면 selector → PENDING + Gemini 비동기.
 *       본인 고객 0건이면 status="empty".</li>
 *   <li>POST /api/v1/fc/match/today/retry — failed 또는 stale pending 재호출.</li>
 *   <li>POST /api/v1/fc/match/today/change?customerId= — 다른 고객 선택. 같은 customer 재선택 시 캐시.</li>
 * </ul>
 *
 * <p>프론트 폴링: pending 응답 받으면 3초 간격 GET 재호출.
 */
@RestController
@RequestMapping("/api/v1/fc/match")
@RequiredArgsConstructor
public class FcMatchController {

    private final FcMatchService service;

    @GetMapping("/today")
    public Map<String, Object> getToday(@CurrentFcUser FcUserContext user) {
        FcMatchDetail detail = service.getToday(user.getNoEmp());
        return FcApiResponse.ok(detail);
    }

    @PostMapping("/today/retry")
    public Map<String, Object> retry(@CurrentFcUser FcUserContext user) {
        FcMatchDetail detail = service.retry(user.getNoEmp());
        return FcApiResponse.ok(detail);
    }

    @PostMapping("/today/change")
    public Map<String, Object> change(@CurrentFcUser FcUserContext user,
                                      @RequestParam Long customerId) {
        FcMatchDetail detail = service.changeCustomer(user.getNoEmp(), customerId);
        return FcApiResponse.ok(detail);
    }
}
