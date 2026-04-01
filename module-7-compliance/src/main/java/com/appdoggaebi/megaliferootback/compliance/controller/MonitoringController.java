package com.appdoggaebi.megaliferootback.compliance.controller;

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
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String progressStatus,
            @RequestParam(required = false) String employeeCode) {
        return monitoringService.findHighAmountLapseResponse(baseMonth, progressStatus, employeeCode);
    }

    @GetMapping("/duplicate-contracts")
    public ResponseRiskDuplicateContractPage getDuplicateContracts(
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String employeeCode) {
        return monitoringService.findDuplicateContractsResponse(baseMonth, employeeCode);
    }

    @GetMapping("/self-contracts")
    public ResponseRiskSelfContractPage getSelfContracts(
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String employeeCode) {
        return monitoringService.findSelfContractsResponse(baseMonth, employeeCode);
    }

    @GetMapping("/inactive-agents")
    public ResponseRiskInactiveAgentPage getInactiveAgents(
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String progressStatus,
            @RequestParam(required = false) String employeeCode) {
        return monitoringService.findInactiveAgentsResponse(baseMonth, progressStatus, employeeCode);
    }

    @GetMapping("/month-end-concentrated")
    public ResponseRiskMonthEndConcentratedPage getMonthEndConcentrated(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String employeeCode) {
        return monitoringService.findMonthEndConcentratedResponse(performanceMonth, category, employeeCode);
    }
}
