package com.appdoggaebi.megaliferootback.contract.controller;

import com.appdoggaebi.megaliferootback.contract.domain.response.*;
import com.appdoggaebi.megaliferootback.contract.service.ContractService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/contract")
@Slf4j
public class ContractSubController {

    private final ContractService contractService;

    /**
     * 쉐어현황 (사업단 메뉴)
     */
    @GetMapping("/share-status")
    public ResponseCommissionShareHolderPage getShareStatus(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeCode) {

        return contractService.searchShareStatusResponse(storeCode, employeeCode);
    }

    /**
     * 미유지(연체/실효)
     */
    @GetMapping("/overdue-lapsed")
    public ResponseOverdueLapsedPage getOverdueLapsed(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String insuranceTypeCode,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String collectionStatus,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String contractMonthFrom,
            @RequestParam(required = false) String contractMonthTo,
            @RequestParam(required = false) String lastPaymentMonthFrom,
            @RequestParam(required = false) String lastPaymentMonthTo,
            @RequestParam(required = false) String contractorName,
            @RequestParam(required = false) String insuredName,
            @RequestParam(required = false) String productCategory,
            @RequestParam(required = false) String installmentFrom,
            @RequestParam(required = false) String installmentTo) {

        return contractService.searchOverdueLapsedResponse(
                storeCode, insuranceTypeCode, insuranceCompanyCode, collectionStatus,
                employeeCode, policyNumber,
                contractMonthFrom, contractMonthTo,
                lastPaymentMonthFrom, lastPaymentMonthTo,
                contractorName, insuredName,
                productCategory, installmentFrom, installmentTo);
    }

    /**
     * 보험상품비교 확인서출력
     */
    @GetMapping("/insurance-comparison")
    public ResponseInsuranceComparisonPage getInsuranceComparison(
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String contractorName,
            @RequestParam(required = false) String productName,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeCode) {

        return contractService.searchInsuranceComparisonResponse(
                startDate, endDate, insuranceCompanyCode,
                contractorName, productName,
                storeCode, employeeCode);
    }

    /**
     * 수금이관 조회
     */
    @GetMapping("/collection-transfer")
    public ResponseCollectionTransferPage getCollectionTransfer(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String transferDateFrom,
            @RequestParam(required = false) String transferDateTo,
            @RequestParam(required = false) String sentEmployeeCode,
            @RequestParam(required = false) String receivedEmployeeCode,
            @RequestParam(required = false) String transferType,
            @RequestParam(required = false) String transferReason,
            @RequestParam(required = false) String orgCriteria) {

        return contractService.searchCollectionTransferResponse(
                storeCode, transferDateFrom, transferDateTo,
                sentEmployeeCode, receivedEmployeeCode,
                transferType, transferReason, orgCriteria);
    }

    /**
     * 유지율(확정) FP별
     */
    @GetMapping("/retention-rate")
    public ResponseRetentionRatePage getRetentionRate(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String calculationMonth,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String insuranceTypeCode,
            @RequestParam(required = false) String employmentStatus,
            @RequestParam(required = false) String personnelAttentionStatus,
            @RequestParam(required = false) String searchCriteria) {

        return contractService.searchRetentionRateResponse(
                storeCode, employeeCode, employeeName,
                calculationMonth, insuranceCompanyCode, insuranceTypeCode,
                employmentStatus, personnelAttentionStatus, searchCriteria);
    }

    /**
     * 유지율(고액) FP별
     */
    @GetMapping("/retention-rate-high")
    public ResponseRetentionRatePage getRetentionRateHigh(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String calculationMonth,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String insuranceTypeCode,
            @RequestParam(required = false) String employmentStatus,
            @RequestParam(required = false) String personnelAttentionStatus,
            @RequestParam(required = false) String searchCriteria) {

        return contractService.searchRetentionRateHighResponse(
                storeCode, employeeCode, employeeName,
                calculationMonth, insuranceCompanyCode, insuranceTypeCode,
                employmentStatus, personnelAttentionStatus, searchCriteria);
    }
}
