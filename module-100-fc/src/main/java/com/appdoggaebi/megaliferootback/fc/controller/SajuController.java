package com.appdoggaebi.megaliferootback.fc.controller;
import com.appdoggaebi.megaliferootback.fc.security.RequiresSubscription;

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

@RequiresSubscription
@RestController
@RequestMapping("/api/v1/fc/ai/saju")
public class SajuController {

    private final SajuService service;

    public SajuController(SajuService service) {
        this.service = service;
    }

    /**
     * 사주풀이 + 보장 인사이트 산출.
     * 프론트는 InsuranceReport 에서 추출한 SajuPromptContext 만 보냄.
     * 백엔드는 프롬프트 조립 + Gemini 호출 + 한자 제거 후처리.
     *
     * 전체 폴백 실패 시 content=null 로 반환 (프론트가 placeholder 처리).
     */
    @PostMapping
    public Map<String, Object> compute(@CurrentEmployeeCode String employeeCode,
                                       @RequestBody SajuPromptContext context) {
        SajuResult result = service.compute(context);
        return FcApiResponse.ok(result);
    }
}
