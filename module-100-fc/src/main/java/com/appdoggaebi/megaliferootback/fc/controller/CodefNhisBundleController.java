package com.appdoggaebi.megaliferootback.fc.controller;
import com.appdoggaebi.megaliferootback.fc.security.RequiresSubscription;

import com.appdoggaebi.megaliferootback.fc.security.CurrentEmployeeCode;
import com.appdoggaebi.megaliferootback.fc.domain.dto.NhisBundleAuthInput;
import com.appdoggaebi.megaliferootback.fc.domain.response.NhisBundleResponse;
import com.appdoggaebi.megaliferootback.fc.service.CodefNhisBundleService;
import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * NHIS 다건요청 — 한 번 PASS 인증으로 진료/투약 + 건강검진 동시 조회.
 *
 * CODEF 가이드에 따르면 같은 id 묶음의 두 요청은 서버에서 sequential 처리되므로
 * 컨트롤러는 한 사이클 전체를 한 번에 처리하는 단일 endpoint 만 노출.
 * (옛 start/resume 분리 endpoint 는 가이드와 맞지 않아 제거)
 */
@RequiresSubscription
@RestController
@RequestMapping("/api/v1/fc/codef/nhis-bundle")
public class CodefNhisBundleController {

    private final CodefNhisBundleService service;

    public CodefNhisBundleController(CodefNhisBundleService service) {
        this.service = service;
    }

    /**
     * 한 번의 PASS 인증으로 두 API 결과 수신.
     * 응답 대기 시간 = 사용자 PASS 인증 시간 + CODEF 처리 시간 (대략 30~120초).
     */
    @PostMapping("/process")
    public Map<String, Object> process(@CurrentEmployeeCode String employeeCode,
                                       @RequestBody NhisBundleAuthInput input) {
        NhisBundleResponse res = service.process(employeeCode, input);
        return FcApiResponse.ok(res);
    }
}
