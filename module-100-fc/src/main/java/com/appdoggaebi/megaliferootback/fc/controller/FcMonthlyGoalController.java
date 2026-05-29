package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcMonthlyGoalWriteRequest;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcMonthlyGoalDetail;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import com.appdoggaebi.megaliferootback.fc.service.FcMonthlyGoalService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * FC 월간 목표 REST. 본인 데이터만.
 *
 * <ul>
 *   <li>GET /api/v1/fc/goals/current — 서버 today 기준 이번 달</li>
 *   <li>GET /api/v1/fc/goals/{month} — yyyy-MM (예: 2026-05)</li>
 *   <li>PUT /api/v1/fc/goals/{month} — upsert. body: {goalAmount, goalContracts}</li>
 * </ul>
 */
@RestController
@RequestMapping("/api/v1/fc/goals")
@RequiredArgsConstructor
public class FcMonthlyGoalController {

    private final FcMonthlyGoalService service;

    @GetMapping("/current")
    public Map<String, Object> getCurrent(@CurrentFcUser FcUserContext user) {
        FcMonthlyGoalDetail detail = service.getGoal(user.getNoEmp(), "current");
        return FcApiResponse.ok(detail);
    }

    @GetMapping("/{month}")
    public Map<String, Object> get(@CurrentFcUser FcUserContext user,
                                   @PathVariable String month) {
        FcMonthlyGoalDetail detail = service.getGoal(user.getNoEmp(), month);
        return FcApiResponse.ok(detail);
    }

    @PutMapping("/{month}")
    public Map<String, Object> upsert(@CurrentFcUser FcUserContext user,
                                      @PathVariable String month,
                                      @RequestBody FcMonthlyGoalWriteRequest req) {
        FcMonthlyGoalDetail detail = service.upsert(user.getNoEmp(), month, req);
        return FcApiResponse.ok(detail);
    }
}
