package com.appdoggaebi.megaliferootback.commission.controller;

import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionPaymentBranchDetailPage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionSummaryEmployeePage;
import com.appdoggaebi.megaliferootback.commission.service.TransferFundStatementService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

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

        // storeCode가 있고 하위 조직 계층이 없으면 storeCode를 최상위 조직으로 사용 (BFS 탐색)
        String effectiveHq = headquartersCode;
        if (storeCode != null && !storeCode.isBlank()) {
            if (headquartersCode == null || headquartersCode.isBlank()) {
                effectiveHq = storeCode;
            }
        }
        return transferFundStatementService.findMonthlySettlement(
                performanceMonth, effectiveHq, branchCode, subBranchCode, centerCode, teamCode,
                commissionGrade, excludePayment, displayType);
    }

    /**
     * 이전자금명세서 요약 조회 (로컬 DB 기반 — Pay_증권번호별수수료 + Pay_수수료_예외처리2)
     * GET /api/v1/commission/transfer-fund/summary?performanceMonth=202601&storeCode=0000000010
     */
    @GetMapping("/summary")
    public Map<String, Object> getTransferFundSummary(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String storeCode) {

        Map<String, Object> response = new LinkedHashMap<>();
        try {
            List<Map<String, String>> rows = transferFundStatementService.findTransferFundSummary(
                    performanceMonth, storeCode);
            response.put("result", true);
            response.put("message", "조회 성공");
            response.put("content", rows);
            response.put("totalElements", rows.size());
        } catch (Exception e) {
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
        }
        return response;
    }
}
