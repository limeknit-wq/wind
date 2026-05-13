package com.appdoggaebi.megaliferootback.compliance.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseRiskHighAmountLapsePage;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseRiskDuplicateContractPage;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseRiskSelfContractPage;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseRiskInactiveAgentPage;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseRiskMonthEndConcentratedPage;
import com.appdoggaebi.megaliferootback.compliance.service.MonitoringService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/compliance/monitoring")
public class MonitoringController {

    private final MonitoringService monitoringService;

    @GetMapping("/high-amount-lapse")
    public ResponseRiskHighAmountLapsePage getHighAmountLapse(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String progressStatus,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return monitoringService.findHighAmountLapseResponse(storeCode, baseMonth, progressStatus, employeeCode, page, size);
    }

    @GetMapping("/duplicate-contracts")
    public ResponseRiskDuplicateContractPage getDuplicateContracts(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String progressStatus,
            @RequestParam(required = false) String category,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return monitoringService.findDuplicateContractsResponse(storeCode, baseMonth, employeeCode, progressStatus, category, page, size);
    }

    @GetMapping("/self-contracts")
    public ResponseRiskSelfContractPage getSelfContracts(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return monitoringService.findSelfContractsResponse(storeCode, baseMonth, employeeCode, page, size);
    }

    @GetMapping("/inactive-agents")
    public ResponseRiskInactiveAgentPage getInactiveAgents(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String progressStatus,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return monitoringService.findInactiveAgentsResponse(storeCode, baseMonth, progressStatus, employeeCode, page, size);
    }

    @GetMapping("/contract-multi")
    public GenericPageResponse getContractMulti(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return monitoringService.findContractMultiResponse(storeCode, baseMonth, employeeCode, page, size);
    }

    @GetMapping("/month-end-concentrated")
    public ResponseRiskMonthEndConcentratedPage getMonthEndConcentrated(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return monitoringService.findMonthEndConcentratedResponse(storeCode, performanceMonth, category, employeeCode, page, size);
    }
}
