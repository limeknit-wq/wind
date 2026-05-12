package com.appdoggaebi.megaliferootback.fc.codef.contract.controller;

import com.appdoggaebi.megaliferootback.fc.auth.CurrentEmployeeCode;
import com.appdoggaebi.megaliferootback.fc.codef.contract.dto.ContractInfoAuthInput;
import com.appdoggaebi.megaliferootback.fc.codef.contract.dto.ContractResumeRequest;
import com.appdoggaebi.megaliferootback.fc.codef.contract.service.CodefContractService;
import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/planner/codef/contract")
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
