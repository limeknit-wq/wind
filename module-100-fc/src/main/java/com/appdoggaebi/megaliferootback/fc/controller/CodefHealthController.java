package com.appdoggaebi.megaliferootback.fc.controller;
import com.appdoggaebi.megaliferootback.fc.security.RequiresSubscription;

import com.appdoggaebi.megaliferootback.fc.security.CurrentEmployeeCode;
import com.appdoggaebi.megaliferootback.fc.domain.dto.HealthCheckupAuthInput;
import com.appdoggaebi.megaliferootback.fc.domain.dto.HealthResumeRequest;
import com.appdoggaebi.megaliferootback.fc.service.CodefHealthService;
import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RequiresSubscription
@RestController
@RequestMapping("/api/v1/fc/codef/health")
public class CodefHealthController {

    private final CodefHealthService service;

    public CodefHealthController(CodefHealthService service) {
        this.service = service;
    }

    /**
     * 1차 — 간편인증 시작. employeeCode 파라미터는 인증 확인용 (CODEF 호출에는 쓰지 않음).
     */
    @PostMapping("/start")
    public Map<String, Object> start(@CurrentEmployeeCode String employeeCode,
                                     @RequestBody HealthCheckupAuthInput input) {
        return FcApiResponse.ok(service.start(input));
    }

    /**
     * 2차 — 사용자가 모바일에서 인증 완료한 뒤 호출.
     */
    @PostMapping("/resume")
    public Map<String, Object> resume(@CurrentEmployeeCode String employeeCode,
                                      @RequestBody HealthResumeRequest req) {
        return FcApiResponse.ok(service.resume(req.getInput(), req.getTwoWay()));
    }
}
