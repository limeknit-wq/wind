package com.appdoggaebi.megaliferootback.hr.controller;

import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseEmployeeUserInfoPage;
import com.appdoggaebi.megaliferootback.hr.service.AgentCodeService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/hr/agent-codes")
@Slf4j
public class AgentCodeController {

    private final AgentCodeService agentCodeService;

    /**
     * 사용인코드 목록 조회 (필터 조건 적용)
     * - employeeCode: 사원코드로 필터
     * - insuranceCompanyCode: 보험사코드로 필터
     * - agentCode: 사용인코드로 필터
     * - settlementStoreCode: 정산점포코드로 필터
     */
    @GetMapping
    public ResponseEmployeeUserInfoPage getAgentCodes(
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String agentCode,
            @RequestParam(required = false) String settlementStoreCode,
            @PageableDefault(size = 20) Pageable pageable) {

        return agentCodeService.findAgentCodesResponse(employeeCode, insuranceCompanyCode, agentCode, settlementStoreCode, pageable);
    }
}
