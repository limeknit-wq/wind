package com.appdoggaebi.megaliferootback.controller;

import com.appdoggaebi.megaliferootback.commission.domain.response.*;
import com.appdoggaebi.megaliferootback.commission.service.CommissionPaymentService;
import com.appdoggaebi.megaliferootback.commission.service.CommissionReserveService;
import com.appdoggaebi.megaliferootback.commission.service.CommissionSummaryService;
import com.appdoggaebi.megaliferootback.commission.service.UnrecoveredService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/commission")
@Slf4j
public class CommissionController {

    private final CommissionSummaryService commissionSummaryService;
    private final CommissionPaymentService commissionPaymentService;
    private final CommissionReserveService commissionReserveService;
    private final UnrecoveredService unrecoveredService;

    // ── Summary endpoints ──

    @GetMapping("/summary")
    public ResponseCommissionSummaryEmployeePage getSummary(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam(required = false) String centerCode,
            @RequestParam(required = false) String teamCode,
            @RequestParam(required = false) String employeeCode) {
        return commissionSummaryService.findByPerformanceMonthResponse(performanceMonth,
                headquartersCode, branchCode, subBranchCode, centerCode, teamCode, employeeCode);
    }

    @GetMapping("/summary/personal")
    public ResponseCommissionSummaryEmployeePage getPersonalSummary(
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String startMonth,
            @RequestParam(required = false) String endMonth) {
        return commissionSummaryService.findPersonalHistoryResponse(employeeCode, startMonth, endMonth);
    }

    // ── Payment endpoints ──

    @GetMapping("/payment/by-agent")
    public ResponsePayPaymentByItemPage getPaymentByAgent(
            @RequestParam(required = false) String paymentMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String commissionCode) {
        return commissionPaymentService.searchPaymentByAgentResponse(paymentMonth, employeeCode, commissionCode);
    }

    @GetMapping("/payment/by-policy")
    public ResponsePayPaymentByPolicyPage getPaymentByPolicy(
            @RequestParam(required = false) String paymentMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String commissionCode) {
        return commissionPaymentService.searchPaymentByPolicyResponse(paymentMonth, employeeCode,
                policyNumber, commissionCode);
    }

    @GetMapping("/payment/detail")
    public ResponseCommissionDetailEmployeePage getPaymentDetail(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String employeeCode) {
        return commissionPaymentService.findPaymentDetailResponse(performanceMonth, employeeCode);
    }

    @GetMapping("/payment/list")
    public ResponseCommissionDetailEmployeePage getPaymentList(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String headquartersCode) {
        return commissionPaymentService.findCommissionListResponse(performanceMonth, headquartersCode);
    }

    // ── Reserve endpoints ──

    @GetMapping("/reserve")
    public ResponseCommissionAccumulationPage getReserve(
            @RequestParam(required = false) String accumulationDate,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String accumulationType,
            @RequestParam(required = false) String headquartersCode) {
        return commissionReserveService.searchResponse(accumulationDate, employeeCode,
                accumulationType, headquartersCode);
    }

    // ── Unreturned endpoints ──

    @GetMapping("/unreturned")
    public ResponseUnrecoveredMasterPage getUnreturned(
            @RequestParam(required = false) String unrecoveredDate,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String headquartersCode) {
        return unrecoveredService.searchResponse(unrecoveredDate, employeeCode, headquartersCode);
    }
}
