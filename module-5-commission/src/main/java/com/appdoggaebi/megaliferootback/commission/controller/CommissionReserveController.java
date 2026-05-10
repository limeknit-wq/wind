package com.appdoggaebi.megaliferootback.commission.controller;

import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionAccumulationPage;
import com.appdoggaebi.megaliferootback.commission.service.CommissionReserveService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/commission/reserve")
public class CommissionReserveController {

    private final CommissionReserveService commissionReserveService;

    /**
     * 적립금관리 - 적립금 목록 조회 (필터 지원)
     * GET /api/v1/commission/reserve?accumulationDate=...&employeeCode=...&accumulationType=...&headquartersCode=...
     */
    @GetMapping
    public ResponseCommissionAccumulationPage getReserveList(
            @RequestParam(required = false) String accumulationDate,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String accumulationType,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10000") int size) {

        String effectiveHq = (storeCode != null && !storeCode.isBlank() && (headquartersCode == null || headquartersCode.isBlank()))
                ? storeCode : headquartersCode;
        return commissionReserveService.searchResponse(
                accumulationDate, employeeCode, accumulationType, effectiveHq, page, size);
    }
}
