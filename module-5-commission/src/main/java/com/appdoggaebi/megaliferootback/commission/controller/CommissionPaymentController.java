package com.appdoggaebi.megaliferootback.commission.controller;

import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionDetailEmployeePage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponsePayPaymentByItemPage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponsePayPaymentByPolicyPage;
import com.appdoggaebi.megaliferootback.commission.service.CommissionPaymentService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/commission/payment")
public class CommissionPaymentController {

    private final CommissionPaymentService commissionPaymentService;

    /**
     * 지급수수료(설계사별) - 인명별항목 조회
     * GET /api/v1/commission/payment/by-agent?paymentMonth=202603&employeeCode=...&commissionCode=...
     */
    @GetMapping("/by-agent")
    public ResponsePayPaymentByItemPage getPaymentByAgent(
            @RequestParam(required = false) String paymentMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String commissionCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {

        return commissionPaymentService.searchPaymentByAgentResponse(
                paymentMonth, employeeCode, commissionCode, page, size);
    }

    /**
     * 지급수수료(증번별) - 증권번호별항목 조회
     * GET /api/v1/commission/payment/by-policy?paymentMonth=202603&employeeCode=...&policyNumber=...
     */
    @GetMapping("/by-policy")
    public ResponsePayPaymentByPolicyPage getPaymentByPolicy(
            @RequestParam(required = false) String paymentMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String commissionCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {

        return commissionPaymentService.searchPaymentByPolicyResponse(
                paymentMonth, employeeCode, policyNumber, commissionCode, page, size);
    }

    /**
     * 지급상세내역(표준) - 수수료상세_사원 조회
     * GET /api/v1/commission/payment/detail?performanceMonth=202201&storeCode=...
     */
    @GetMapping("/detail")
    public ResponseCommissionDetailEmployeePage getPaymentDetail(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String performanceMonthTo,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String contractType,
            @RequestParam(required = false) String insuranceTypeCode,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String commissionType,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10000") int size) {

        return commissionPaymentService.findPaymentDetailResponse(
                performanceMonth, performanceMonthTo, storeCode,
                employeeCode, policyNumber, contractType, insuranceTypeCode,
                insuranceCompanyCode, commissionType, page, size);
    }

    /**
     * 수수료건별리스트 - 업적년월 기준 수수료 목록
     * GET /api/v1/commission/payment/list?performanceMonth=202201&storeCode=0000000010
     */
    @GetMapping("/list")
    public ResponseCommissionDetailEmployeePage getCommissionList(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String insuranceTypeCode,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10000") int size) {

        String effectiveHq = (storeCode != null && !storeCode.isBlank() && (headquartersCode == null || headquartersCode.isBlank()))
                ? storeCode : headquartersCode;
        return commissionPaymentService.findCommissionListResponse(
                performanceMonth, effectiveHq, insuranceTypeCode, insuranceCompanyCode,
                policyNumber, employeeCode, page, size);
    }
}
