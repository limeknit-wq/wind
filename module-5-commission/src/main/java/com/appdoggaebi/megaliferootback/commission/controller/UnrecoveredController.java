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
     * 미환수 요약 조회 (사원별 최신행 + 건수/전월금액/당월환수금액/당월미환수잔액)
     */
    @GetMapping
    public ResponseUnrecoveredMasterPage getSummary(
            @RequestParam(required = false) String paymentMonth,
            @RequestParam(required = false) String unrecoveredDate,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10000") int size) {

        String effectivePayment = paymentMonth != null ? paymentMonth : unrecoveredDate;
        return unrecoveredService.searchSummaryResponse(
                effectivePayment, storeCode, employeeCode, page, size);
    }

    /**
     * 미환수 상세 조회 (특정 사원 전체 이력, 내림차순)
     */
    @GetMapping("/detail")
    public ResponseUnrecoveredMasterPage getDetail(
            @RequestParam String employeeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10000") int size) {

        return unrecoveredService.searchDetailResponse(
                employeeCode, startDate, endDate, page, size);
    }
}
