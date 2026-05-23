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
     * 적립금관리 - 요약 조회 (사원별 최신행 + 건수/전월잔액/당월잔액)
     */
    @GetMapping
    public ResponseCommissionAccumulationPage getSummary(
            @RequestParam(required = false) String accumulationDate,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String accumulationType,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10000") int size) {

        return commissionReserveService.searchSummaryResponse(
                accumulationDate, storeCode, employeeCode, accumulationType, page, size);
    }

    /**
     * 적립금관리 - 상세 조회 (특정 사원의 전체 이력 + 행별 전월잔액/당월잔액)
     * 적립일자 내림차순 정렬
     */
    @GetMapping("/detail")
    public ResponseCommissionAccumulationPage getDetail(
            @RequestParam String employeeCode,
            @RequestParam(required = false) String accumulationType,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10000") int size) {

        return commissionReserveService.searchDetailResponse(
                employeeCode, accumulationType, startDate, endDate, page, size);
    }
}
