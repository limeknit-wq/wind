package com.appdoggaebi.megaliferootback.fc.codef.healthAge.controller;

import com.appdoggaebi.megaliferootback.fc.auth.CurrentEmployeeCode;
import com.appdoggaebi.megaliferootback.fc.codef.healthAge.dto.HealthAgeAuthInput;
import com.appdoggaebi.megaliferootback.fc.codef.healthAge.dto.HealthAgeResumeRequest;
import com.appdoggaebi.megaliferootback.fc.codef.healthAge.service.CodefHealthAgeService;
import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/planner/codef/health-age")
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
