package com.appdoggaebi.megaliferootback.commission.controller;

import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionPaymentBranchDetailPage;
import com.appdoggaebi.megaliferootback.commission.service.CommissionPaymentBranchDetailService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/commission/payment/branch-detail")
@Slf4j
public class CommissionPaymentBranchDetailController {

    private final CommissionPaymentBranchDetailService commissionPaymentBranchDetailService;

    /**
     * FC수당내역 목록 조회
     */
    @GetMapping
    public ResponseCommissionPaymentBranchDetailPage getList(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {

        return commissionPaymentBranchDetailService.findResponse(
                performanceMonth, headquartersCode, branchCode, subBranchCode, page, size);
    }
}
