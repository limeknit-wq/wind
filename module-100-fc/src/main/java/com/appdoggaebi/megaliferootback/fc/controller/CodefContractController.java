package com.appdoggaebi.megaliferootback.fc.controller;
import com.appdoggaebi.megaliferootback.fc.security.RequiresSubscription;

import com.appdoggaebi.megaliferootback.fc.security.CurrentEmployeeCode;
import com.appdoggaebi.megaliferootback.fc.domain.dto.ContractInfoAuthInput;
import com.appdoggaebi.megaliferootback.fc.domain.dto.ContractResumeRequest;
import com.appdoggaebi.megaliferootback.fc.service.CodefContractService;
import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RequiresSubscription
@RestController
@RequestMapping("/api/v1/fc/codef/contract")
public class CodefContractController {

    private final CodefContractService service;

    public CodefContractController(CodefContractService service) {
        this.service = service;
    }

    /** 1차 — credit4u 본인인증 시작 (SMS 또는 PASS 발송) */
    @PostMapping("/start")
    public Map<String, Object> start(@CurrentEmployeeCode String employeeCode,
                                     @RequestBody ContractInfoAuthInput input) {
        return FcApiResponse.ok(service.start(input));
    }

    /** 2차 — SMS 인증번호 입력 후 또는 PASS 인증 완료 후 */
    @PostMapping("/resume")
    public Map<String, Object> resume(@CurrentEmployeeCode String employeeCode,
                                      @RequestBody ContractResumeRequest req) {
        return FcApiResponse.ok(service.resume(req.getInput(), req.getTwoWay(), req.getVerify()));
    }
}
