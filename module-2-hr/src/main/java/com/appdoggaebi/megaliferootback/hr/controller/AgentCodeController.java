package com.appdoggaebi.megaliferootback.hr.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseEmployeeUserInfoPage;
import com.appdoggaebi.megaliferootback.hr.service.AgentCodeService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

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
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String employmentType,
            @PageableDefault(size = 20) Pageable pageable) {

        return agentCodeService.findAgentCodesResponse(employeeCode, insuranceCompanyCode, agentCode, settlementStoreCode, storeCode, employeeName, employmentType, pageable);
    }

    /**
     * 사용인코드(사원) — 사원별 피벗 형식 조회
     * 한 행에 사원정보 + 각 보험사별 사용인코드 (ISRxxx_CODE)
     * - codeType: 코드구분 (신코드(위촉코드)/구코드(해촉코드))
     */
    @GetMapping("/by-employee")
    public GenericPageResponse getAgentCodesByEmployee(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String agentCode,
            @RequestParam(required = false) String codeType) {
        List<Map<String, Object>> result = agentCodeService.findAgentCodesByEmployee(
                storeCode, employeeCode, employeeName, agentCode, codeType);
        return GenericPageResponse.success(result, (long) result.size(), 1, result.size(), 0);
    }

    /**
     * 사용인코드_사업단(보험사) — 사업단 테이블 기반 보험사별 사용인코드 조회
     * - codeType: 코드구분 (전체/신코드(위촉코드)/구코드(해촉코드))
     */
    @GetMapping("/business-unit")
    public GenericPageResponse getAgentCodesBusinessUnit(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String agentCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String codeType,
            @RequestParam(required = false) String insuranceCompanyCode) {
        List<Map<String, Object>> result = agentCodeService.findAgentCodesBusinessD(
                storeCode, agentCode, employeeCode, employeeName, codeType, insuranceCompanyCode);
        return GenericPageResponse.success(result, (long) result.size(), 1, result.size(), 0);
    }
}
