package com.appdoggaebi.megaliferootback.fc.codef.bundle.controller;

import com.appdoggaebi.megaliferootback.fc.auth.CurrentEmployeeCode;
import com.appdoggaebi.megaliferootback.fc.codef.bundle.dto.NhisBundleAuthInput;
import com.appdoggaebi.megaliferootback.fc.codef.bundle.dto.NhisBundleResponse;
import com.appdoggaebi.megaliferootback.fc.codef.bundle.dto.NhisBundleResumeRequest;
import com.appdoggaebi.megaliferootback.fc.codef.bundle.dto.NhisBundleStartResponse;
import com.appdoggaebi.megaliferootback.fc.codef.bundle.service.CodefNhisBundleService;
import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * NHIS 묶음 호출 컨트롤러 — 진료/투약 + 건강검진 + 건강나이를 한 번 인증으로.
 */
@RestController
@RequestMapping("/api/v1/planner/codef/nhis-bundle")
public class CodefNhisBundleController {

    private final CodefNhisBundleService service;

    public CodefNhisBundleController(CodefNhisBundleService service) {
        this.service = service;
    }

    /** 1차 — 묶음 id 발급 + 진료/투약 1차 호출 (2-way 응답 기대). */
    @PostMapping("/start")
    public Map<String, Object> start(@CurrentEmployeeCode String employeeCode,
                                     @RequestBody NhisBundleAuthInput input) {
        NhisBundleStartResponse res = service.start(input);
        return FcApiResponse.ok(res);
    }

    /** 2차 — 사용자 PASS 1번 인증 완료 후 호출. 3개 twoWay 컨텍스트로 일괄 2차 호출. */
    @PostMapping("/resume")
    public Map<String, Object> resume(@CurrentEmployeeCode String employeeCode,
                                      @RequestBody NhisBundleResumeRequest req) {
        NhisBundleResponse res = service.resume(req);
        return FcApiResponse.ok(res);
    }
}
