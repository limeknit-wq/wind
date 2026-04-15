package com.appdoggaebi.megaliferootback.commission.controller;

import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionPaymentBranchSummaryPage;
import com.appdoggaebi.megaliferootback.commission.service.CommissionPaymentBranchSummaryService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/commission/payment/branch-summary")
@Slf4j
public class CommissionPaymentBranchSummaryController {

    private final CommissionPaymentBranchSummaryService commissionPaymentBranchSummaryService;

    /**
     * 수수료지급현황 목록 조회
     */
    @GetMapping
    public ResponseCommissionPaymentBranchSummaryPage getList(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String category,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {

        return commissionPaymentBranchSummaryService.findResponse(
                performanceMonth, employeeCode, category, page, size);
    }
}
