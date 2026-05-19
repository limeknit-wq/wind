package com.appdoggaebi.megaliferootback.accounting.controller;

import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseBranchDeductPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseDivisionDeductPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseDivisionPremiumPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseProfitLossCommissionPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseProfitLossPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseProfitLossSChPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseYearBizResultPage;
import com.appdoggaebi.megaliferootback.accounting.service.ProfitLossService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/accounting/profit-loss")
@Slf4j
public class ProfitLossController {

    private final ProfitLossService profitLossService;

    /**
     * 사업단 손익 조회 (업적년월 범위 + 지사코드)
     */
    @GetMapping
    public ResponseProfitLossPage getProfitLoss(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String businessUnit,
            @RequestParam(required = false) String branchCode) {

        // businessUnit은 branchCode의 프론트 alias
        String effectiveBranch = (branchCode != null && !branchCode.isEmpty()) ? branchCode : businessUnit;
        return profitLossService.findProfitLossResponse(performanceMonth, startDate, endDate, effectiveBranch);
    }

    /**
     * 사업단 손익 수수료 조회
     */
    @GetMapping("/commission")
    public ResponseProfitLossCommissionPage getProfitLossCommission(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String branchCode) {

        return profitLossService.findProfitLossCommissionResponse(performanceMonth, branchCode);
    }

    /**
     * 사업단 손익 시책 조회
     */
    @GetMapping("/policy")
    public ResponseProfitLossSChPage getProfitLossSCh(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String branchCode) {

        return profitLossService.findProfitLossSChResponse(performanceMonth, branchCode);
    }

    /**
     * 지사공제 조회 (업적년월 + 부서코드)
     */
    @GetMapping("/branch-deduct")
    public ResponseBranchDeductPage getBranchDeduct(
            @RequestParam String accyymm,
            @RequestParam(required = false) String cdDept) {

        return profitLossService.findBranchDeductResponse(accyymm, cdDept);
    }

    /**
     * 지사 연간 사업실적 조회 (회계연도 + 지사코드)
     */
    @GetMapping("/year-biz-result")
    public ResponseYearBizResultPage getYearBizResult(
            @RequestParam String accyyyy,
            @RequestParam(required = false) String cdBranch) {

        return profitLossService.findYearBizResultResponse(accyyyy, cdBranch);
    }

    /**
     * 사업단 보험료정산 조회 (업적년월 + 사업단코드)
     */
    @GetMapping("/division-premium")
    public ResponseDivisionPremiumPage getDivisionPremiumAccount(
            @RequestParam String accyymm,
            @RequestParam(required = false) String cdDivision) {

        return profitLossService.findDivisionPremiumAccountResponse(accyymm, cdDivision);
    }

    /**
     * 사업단 공제정산 조회 (업적년월 + 사업단코드)
     */
    @GetMapping("/division-deduct")
    public ResponseDivisionDeductPage getDivisionDeductAccount(
            @RequestParam String accyymm,
            @RequestParam(required = false) String cdDivision) {

        return profitLossService.findDivisionDeductAccountResponse(accyymm, cdDivision);
    }
}
