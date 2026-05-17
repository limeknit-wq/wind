package com.appdoggaebi.megaliferootback.commission.controller;

import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionPaymentBranchDetailPage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionSummaryEmployeePage;
import com.appdoggaebi.megaliferootback.commission.service.TransferFundStatementService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/commission/transfer-fund")
public class TransferFundStatementController {

    private final TransferFundStatementService transferFundStatementService;

    /**
     * 배치명세 조회 (수수료지급_지사상세 + SY_마감_사원마스터 조인)
     * GET /api/v1/commission/transfer-fund/batch?performanceMonth=202603&...
     */
    @GetMapping("/batch")
    public ResponseCommissionPaymentBranchDetailPage getBatchDetail(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam(required = false) String teamCode,
            @RequestParam(required = false) Integer commissionGrade,
            @RequestParam(required = false) String excludePayment,
            @RequestParam(defaultValue = "individual") String displayType) {

        return transferFundStatementService.findBatchDetail(
                performanceMonth, headquartersCode, branchCode, subBranchCode, teamCode,
                commissionGrade, excludePayment, displayType);
    }

    /**
     * 월별 정산 명세서 조회 (수수료집계_사원 + SY_마감_사원마스터 조인)
     * GET /api/v1/commission/transfer-fund/monthly?performanceMonth=202603&...
     */
    @GetMapping("/monthly")
    public ResponseCommissionSummaryEmployeePage getMonthlySettlement(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam(required = false) String centerCode,
            @RequestParam(required = false) String teamCode,
            @RequestParam(required = false) Integer commissionGrade,
            @RequestParam(required = false) String excludePayment,
            @RequestParam(defaultValue = "individual") String displayType) {

        String effectiveHq = (storeCode != null && !storeCode.isBlank() && (headquartersCode == null || headquartersCode.isBlank()))
                ? storeCode : headquartersCode;
        return transferFundStatementService.findMonthlySettlement(
                performanceMonth, effectiveHq, branchCode, subBranchCode, centerCode, teamCode,
                commissionGrade, excludePayment, displayType);
    }
}
