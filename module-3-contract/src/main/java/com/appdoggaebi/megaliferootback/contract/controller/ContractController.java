package com.appdoggaebi.megaliferootback.contract.controller;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseCollectionInfoPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseCollectionNumberManagementPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseCollectionTransferPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseCommissionShareHolderPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractDOTUploadStatus2Page;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMasterGa;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMasterGaPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMasterPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractSGMasterPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractStatusHistoryPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseInsuranceComparisonPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseOverdueLapsedPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponsePaymentHistoryPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseRetentionRatePage;
import com.appdoggaebi.megaliferootback.contract.service.CollectionService;
import com.appdoggaebi.megaliferootback.contract.service.ContractClosingService;
import com.appdoggaebi.megaliferootback.contract.service.ContractService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/contract")
@Slf4j
public class ContractController {

    private final ContractService contractService;
    private final ContractClosingService contractClosingService;
    private final CollectionService collectionService;

    // ── 0_hq/0: 신계약마감 ──

    @GetMapping("/closing/new-contract")
    public ResponseContractMasterPage getNewContractClosing(
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String collectionStatus,
            @RequestParam(required = false) String recruitEmployeeCode,
            @RequestParam(required = false) String collectionEmployeeCode,
            @RequestParam(required = false) String contractType,
            @RequestParam(required = false) String insuranceTypeCode,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String contractorName,
            @RequestParam(required = false) String insuredName,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String managementMode,
            @PageableDefault(size = 20) Pageable pageable) {

        return contractClosingService.searchNewContractClosingResponse(
                insuranceCompanyCode, contractDateFrom, contractDateTo,
                contractStatus, collectionStatus,
                recruitEmployeeCode, collectionEmployeeCode,
                contractType, insuranceTypeCode,
                policyNumber, contractorName, insuredName,
                storeCode, managementMode,
                pageable);
    }

    // ── 0_hq/1: 계약현황(본사) + 0_hq/4: 계약현황(조직) ──

    @GetMapping("/contracts")
    public ResponseContractMasterPage getContracts(
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String contractorName,
            @RequestParam(required = false) String insuredName,
            @RequestParam(required = false) String recruitEmployeeCode,
            @RequestParam(required = false) String collectionEmployeeCode,
            @RequestParam(required = false) String contractType,
            @RequestParam(required = false) String insuranceTypeCode,
            @RequestParam(required = false) String productGroup,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String collectionStatus,
            @RequestParam(required = false) String contractTransferType,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String lastPaymentMonthFrom,
            @RequestParam(required = false) String lastPaymentMonthTo,
            @RequestParam(required = false) String managementMode,
            @RequestParam(required = false) String employeeStatus,
            @RequestParam(required = false, defaultValue = "false") boolean includeClosedDismissed,
            @PageableDefault(size = 20) Pageable pageable) {

        return contractService.searchContractsResponse(
                insuranceCompanyCode, policyNumber,
                contractDateFrom, contractDateTo,
                contractStatus, contractorName, insuredName,
                recruitEmployeeCode, collectionEmployeeCode,
                contractType, insuranceTypeCode, productGroup,
                storeCode, collectionStatus, contractTransferType,
                paymentMethod, lastPaymentMonthFrom, lastPaymentMonthTo,
                managementMode, employeeStatus, includeClosedDismissed, pageable);
    }

    // ── 0_hq/2: 미유지(연체/실효) ──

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

    // ── 0_hq/3: 수금계약조회 ──

    @GetMapping("/collections")
    public ResponseCollectionInfoPage getCollections(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String lastPaymentMonth,
            @RequestParam(required = false) String insuranceTypeCode,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String contractorName,
            @RequestParam(required = false) String insuredName,
            @RequestParam(required = false) String recruitEmployeeCode,
            @RequestParam(required = false) String collectionEmployeeCode,
            @RequestParam(required = false) String managementMode,
            @PageableDefault(size = 20) Pageable pageable) {

        return collectionService.searchCollectionsResponse(
                storeCode,
                lastPaymentMonth, insuranceTypeCode, insuranceCompanyCode,
                policyNumber, contractStatus,
                contractorName, insuredName,
                recruitEmployeeCode, collectionEmployeeCode,
                managementMode,
                pageable);
    }

    // ── 0_hq/5: 유지율(확정) FP별 ──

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

    // ── 0_hq/6: 유지율(고액) FP별 ──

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

    // ── 0_hq/7: 메가넷 업로드 현황 ──

    @GetMapping("/data-upload/status")
    public ResponseContractDOTUploadStatus2Page getUploadStatus() {
        return contractClosingService.findAllUploadStatusResponse();
    }

    // ── 1_business-unit/0: 계약등록(사업단) + 1_business-unit/1: 계약현황(사업단/조직) + 1_business-unit/2: 간편계약등록 ──

    @GetMapping("/contracts/ga")
    public ResponseContractMasterGaPage getContractsGa(
            @RequestParam(required = false) String partnerCompany,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String contractor,
            @RequestParam(required = false) String insured,
            @RequestParam(required = false) String recruitEmployeeCode,
            @RequestParam(required = false) String collectionEmployeeCode,
            @RequestParam(required = false) String contractType,
            @RequestParam(required = false) String insuranceTypeCode,
            @RequestParam(required = false) String productCategory,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String managementMode,
            @RequestParam(required = false) String collectionStatus,
            @RequestParam(required = false, defaultValue = "false") boolean includeClosedDismissed,
            @RequestParam(required = false, defaultValue = "false") boolean simpleRegistrationOnly,
            @RequestParam(required = false) String productName,
            @RequestParam(required = false) String productCode,
            @RequestParam(required = false) String contractorPhone,
            @RequestParam(required = false) String birthDate,
            @RequestParam(required = false) String recruitEmployeeName,
            @RequestParam(required = false) String collectionEmployeeName,
            @PageableDefault(size = 20) Pageable pageable) {

        return contractService.searchContractsGaResponse(
                partnerCompany, policyNumber,
                contractDateFrom, contractDateTo,
                contractStatus, contractor, insured,
                recruitEmployeeCode, collectionEmployeeCode,
                contractType, insuranceTypeCode, productCategory,
                storeCode, paymentMethod, managementMode,
                includeClosedDismissed, simpleRegistrationOnly,
                productName, productCode, contractorPhone, birthDate,
                recruitEmployeeName, collectionEmployeeName,
                pageable);
    }

    @PostMapping("/contracts")
    public ResponseContractMaster registerContract(@RequestBody ContractMaster contractMaster) {
        return contractService.registerContractResponse(contractMaster);
    }

    @PostMapping("/contracts/ga")
    public ResponseContractMasterGa registerContractGa(@RequestBody ContractMasterGa contractMasterGa) {
        return contractService.registerContractGaResponse(contractMasterGa);
    }

    // 계약 상세 조회 (계약등록 사업단 — 상세탭)
    @GetMapping("/contracts/{insuranceCompanyCode}/{policyNumber}")
    public ResponseContractMaster getContract(
            @PathVariable String insuranceCompanyCode,
            @PathVariable String policyNumber) {
        return contractService.findByContractIdResponse(insuranceCompanyCode, policyNumber);
    }

    // 계약상태이력 조회 (계약등록 사업단 — 상태이력탭)
    @GetMapping("/contracts/{insuranceCompanyCode}/{policyNumber}/status-history")
    public ResponseContractStatusHistoryPage getStatusHistories(
            @PathVariable String insuranceCompanyCode,
            @PathVariable String policyNumber) {
        return contractService.findStatusHistoriesResponse(insuranceCompanyCode, policyNumber);
    }

    // 쉐어목록 조회 (계약등록 사업단 — 쉐어탭)
    @GetMapping("/contracts/ga/{contractCode}/shares")
    public ResponseCommissionShareHolderPage getSharesByContractCode(@PathVariable Integer contractCode) {
        return contractService.searchSharesByContractCodeResponse(contractCode);
    }

    // 납입이력 조회 (계약등록 사업단 — 납입탭)
    @GetMapping("/contracts/ga/payment-history")
    public ResponsePaymentHistoryPage getPaymentHistory(
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String policyNumber) {
        return contractService.searchPaymentHistoryResponse(insuranceCompanyCode, policyNumber);
    }

    // ── 1_business-unit/3: 쉐어현황 ──

    @GetMapping("/share-status")
    public ResponseCommissionShareHolderPage getShareStatus(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeCode) {
        return contractService.searchShareStatusResponse(storeCode, employeeCode);
    }

    // ── 2_insurance-compare/0: 보험상품비교 확인서출력 ──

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

    // ── 3_collection-transfer/0: 수금이관 조회 ──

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

    // ── 내부용: 수금마스터 조회 ──

    @GetMapping("/collections/masters")
    public ResponseContractSGMasterPage getCollectionMasters(
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String contractorName,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String dateFrom,
            @RequestParam(required = false) String dateTo,
            @PageableDefault(size = 20) Pageable pageable) {

        return collectionService.searchCollectionMastersResponse(
                insuranceCompanyCode, policyNumber,
                contractorName, contractStatus,
                dateFrom, dateTo,
                pageable);
    }

    @GetMapping("/collections/masters/{insuranceCompanyCode}/{policyNumber}")
    public ResponseContractSGMasterPage getCollectionMasterByPolicy(
            @PathVariable String insuranceCompanyCode,
            @PathVariable String policyNumber) {
        return collectionService.findCollectionMasterByPolicyResponse(insuranceCompanyCode, policyNumber);
    }

    @GetMapping("/collections/number-management")
    public ResponseCollectionNumberManagementPage getCollectionNumbers(
            @RequestParam(required = false) String performanceMonth) {
        return collectionService.findCollectionNumbersResponse(performanceMonth);
    }
}
