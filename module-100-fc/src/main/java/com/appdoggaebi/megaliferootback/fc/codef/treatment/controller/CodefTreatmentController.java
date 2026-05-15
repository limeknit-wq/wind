package com.appdoggaebi.megaliferootback.fc.codef.treatment.controller;

import com.appdoggaebi.megaliferootback.fc.auth.CurrentEmployeeCode;
import com.appdoggaebi.megaliferootback.fc.codef.treatment.dto.TreatmentAuthInput;
import com.appdoggaebi.megaliferootback.fc.codef.treatment.dto.TreatmentResumeRequest;
import com.appdoggaebi.megaliferootback.fc.codef.treatment.service.CodefTreatmentService;
import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/planner/codef/treatment")
public class CodefTreatmentController {

    private final CodefTreatmentService service;

    public CodefTreatmentController(CodefTreatmentService service) {
        this.service = service;
    }

    /** 1차 — 간편인증 시작. */
    @PostMapping("/start")
    public Map<String, Object> start(@CurrentEmployeeCode String employeeCode,
                                     @RequestBody TreatmentAuthInput input) {
        return FcApiResponse.ok(service.start(input));
    }

    /** 2차 — 사용자 모바일 인증 완료 후 호출. */
    @PostMapping("/resume")
    public Map<String, Object> resume(@CurrentEmployeeCode String employeeCode,
                                      @RequestBody TreatmentResumeRequest req) {
        return FcApiResponse.ok(service.resume(req.getInput(), req.getTwoWay()));
    }
}
