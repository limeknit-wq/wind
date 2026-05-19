package com.appdoggaebi.megaliferootback.commission.controller;

import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionSummaryEmployeePage;
import com.appdoggaebi.megaliferootback.commission.service.CommissionSummaryService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/commission/summary")
public class CommissionSummaryController {

    private final CommissionSummaryService commissionSummaryService;

    /**
     * 설계사별현황 / 수당명세서 - 수수료집계 조회 (업적년월 + 조직 필터)
     * activeOnly=Y: SY_마감_사원마스터 최신월도 재직자만 반환 (수당명세서용)
     * GET /api/v1/commission/summary?performanceMonth=202603&headquartersCode=...&activeOnly=Y
     */
    @GetMapping
    public ResponseCommissionSummaryEmployeePage getCommissionSummary(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String performanceMonthTo,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam(required = false) String centerCode,
            @RequestParam(required = false) String teamCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String activeOnly,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10000") int size) {

        // storeCode가 있으면 headquartersCode로 사용 (수수료집계_사원.본부코드 = storeCode)
        String effectiveHqCode = (storeCode != null && !storeCode.isBlank() && (headquartersCode == null || headquartersCode.isBlank()))
                ? storeCode : headquartersCode;

        return commissionSummaryService.findByPerformanceMonthResponse(
                performanceMonth, performanceMonthTo, effectiveHqCode, branchCode, subBranchCode, centerCode, teamCode, employeeCode,
                "Y".equals(activeOnly), page, size);
    }

    /**
     * 수수료내역조회(본인) - 사원코드 기준 개인 수수료 이력 조회
     * GET /api/v1/commission/summary/personal?employeeCode=...&startMonth=...&endMonth=...
     */
    @GetMapping("/personal")
    public ResponseCommissionSummaryEmployeePage getPersonalCommissionHistory(
            @RequestParam String employeeCode,
            @RequestParam(required = false) String startMonth,
            @RequestParam(required = false) String endMonth,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {

        return commissionSummaryService.findPersonalHistoryResponse(employeeCode, startMonth, endMonth, page, size);
    }
}
