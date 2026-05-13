package com.appdoggaebi.megaliferootback.compliance.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.compliance.service.PeriodicReportService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/compliance/periodic-reports")
public class PeriodicReportController {

    private final PeriodicReportService periodicReportService;

    @GetMapping("/{reportNumber}")
    public GenericPageResponse getReport(
            @PathVariable int reportNumber,
            @RequestParam(required = false) String year,
            @RequestParam(required = false) String quarter,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return periodicReportService.getReport(reportNumber, year, quarter, page, size);
    }
}
