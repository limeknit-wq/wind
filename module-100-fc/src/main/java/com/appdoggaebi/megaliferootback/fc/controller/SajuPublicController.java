package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.domain.dto.SajuPromptContext;
import com.appdoggaebi.megaliferootback.fc.domain.response.SajuResult;
import com.appdoggaebi.megaliferootback.fc.service.SajuService;
import com.appdoggaebi.megaliferootback.fc.security.CurrentEmployeeCode;
import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * 편의 기능 — 사주풀이 (무료 개방).
 * 기존 {@link SajuController}(/api/v1/fc/ai/saju)는 @RequiresSubscription 으로 보호되지만,
 * 편의 기능의 단독 사주풀이는 구독 없이 사용 가능해야 하므로 게이팅 없는 별도 엔드포인트로 분리.
 * 계산 로직은 동일하게 {@link SajuService#compute} 재사용 (건강 컨텍스트는 비어 있어도 됨).
 */
@RestController
@RequestMapping("/api/v1/fc/ai/saju-public")
public class SajuPublicController {

    private final SajuService service;

    public SajuPublicController(SajuService service) {
        this.service = service;
    }

    @PostMapping
    public Map<String, Object> compute(@CurrentEmployeeCode String employeeCode,
                                       @RequestBody SajuPromptContext context) {
        SajuResult result = service.computeSimple(context);
        return FcApiResponse.ok(result);
    }
}
