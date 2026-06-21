package com.appdoggaebi.megaliferootback.fc.controller;
import com.appdoggaebi.megaliferootback.fc.security.RequiresSubscription;

import com.appdoggaebi.megaliferootback.fc.security.CurrentEmployeeCode;
import com.appdoggaebi.megaliferootback.fc.domain.dto.HealthAgeAuthInput;
import com.appdoggaebi.megaliferootback.fc.domain.dto.HealthAgeResumeRequest;
import com.appdoggaebi.megaliferootback.fc.service.CodefHealthAgeService;
import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RequiresSubscription
@RestController
@RequestMapping("/api/v1/fc/codef/health-age")
public class CodefHealthAgeController {

    private final CodefHealthAgeService service;

    public CodefHealthAgeController(CodefHealthAgeService service) {
        this.service = service;
    }

    @PostMapping("/start")
    public Map<String, Object> start(@CurrentEmployeeCode String employeeCode,
                                     @RequestBody HealthAgeAuthInput input) {
        return FcApiResponse.ok(service.start(input));
    }

    @PostMapping("/resume")
    public Map<String, Object> resume(@CurrentEmployeeCode String employeeCode,
                                      @RequestBody HealthAgeResumeRequest req) {
        return FcApiResponse.ok(service.resume(req.getInput(), req.getTwoWay()));
    }
}
