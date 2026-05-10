package com.appdoggaebi.megaliferootback.commission.controller;

import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseUnrecoveredMasterPage;
import com.appdoggaebi.megaliferootback.commission.service.UnrecoveredService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/commission/unreturned")
public class UnrecoveredController {

    private final UnrecoveredService unrecoveredService;

    /**
     * 미환수관리 - 미환수 목록 조회 (필터 지원)
     * GET /api/v1/commission/unreturned?unrecoveredDate=...&employeeCode=...&headquartersCode=...
     */
    @GetMapping
    public ResponseUnrecoveredMasterPage getUnrecoveredList(
            @RequestParam(required = false) String unrecoveredDate,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10000") int size) {

        String effectiveHq = (storeCode != null && !storeCode.isBlank() && (headquartersCode == null || headquartersCode.isBlank()))
                ? storeCode : headquartersCode;
        return unrecoveredService.searchResponse(
                unrecoveredDate, employeeCode, effectiveHq, page, size);
    }
}
