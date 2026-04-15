package com.appdoggaebi.megaliferootback.compliance.controller;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskGGSanctionRegistrationManagement;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseSanction;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseSanctionPage;
import com.appdoggaebi.megaliferootback.compliance.service.SanctionService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/compliance/sanctions")
public class SanctionController {

    private final SanctionService sanctionService;

    @GetMapping
    public ResponseSanctionPage getSanctions(
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String sanctionCategory,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return sanctionService.searchSanctionsResponse(
                employeeCode, sanctionCategory, startDate, endDate, page, size);
    }

    @GetMapping("/{serialNumber}")
    public ResponseSanction getSanctionDetail(
            @PathVariable Integer serialNumber) {
        return sanctionService.findSanctionByIdResponse(serialNumber);
    }

    @PostMapping
    public ResponseSanction registerSanction(
            @RequestBody RiskGGSanctionRegistrationManagement sanction) {
        return sanctionService.registerSanctionResponse(sanction);
    }
}
