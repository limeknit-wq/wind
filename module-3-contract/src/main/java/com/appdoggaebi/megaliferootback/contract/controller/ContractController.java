package com.appdoggaebi.megaliferootback.contract.controller;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import com.appdoggaebi.megaliferootback.contract.domain.response.*;
import com.appdoggaebi.megaliferootback.contract.service.ContractService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/contract/contracts")
@Slf4j
public class ContractController {

    private final ContractService contractService;

    /**
     * 계약마스터 목록 조회 (다중 필터)
     * 계약현황(본사/조직/사업단) 화면에서 사용
     */
    @GetMapping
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

    /**
     * 계약마스터_GA 목록 조회 (다중 필터)
     */
    @GetMapping("/ga")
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
            @PageableDefault(size = 20) Pageable pageable) {

        return contractService.searchContractsGaResponse(
                partnerCompany, policyNumber,
                contractDateFrom, contractDateTo,
                contractStatus, contractor, insured,
                recruitEmployeeCode, collectionEmployeeCode,
                contractType, insuranceTypeCode, productCategory,
                storeCode, paymentMethod, managementMode,
                includeClosedDismissed, simpleRegistrationOnly, pageable);
    }

    /**
     * 계약마스터 단건 조회 (보험사코드 + 증권번호)
     */
    @GetMapping("/{insuranceCompanyCode}/{policyNumber}")
    public ResponseContractMaster getContract(
            @PathVariable String insuranceCompanyCode,
            @PathVariable String policyNumber) {

        return contractService.findByContractIdResponse(insuranceCompanyCode, policyNumber);
    }

    /**
     * 계약마스터_GA 단건 조회 (계약코드)
     */
    @GetMapping("/ga/{contractCode}")
    public ResponseContractMasterGa getContractGa(
            @PathVariable Integer contractCode) {

        return contractService.findGaByContractCodeResponse(contractCode);
    }

    /**
     * 계약 등록
     */
    @PostMapping
    public ResponseContractMaster registerContract(
            @RequestBody ContractMaster contractMaster) {

        return contractService.registerContractResponse(contractMaster);
    }

    /**
     * 계약_GA 등록
     */
    @PostMapping("/ga")
    public ResponseContractMasterGa registerContractGa(
            @RequestBody ContractMasterGa contractMasterGa) {

        return contractService.registerContractGaResponse(contractMasterGa);
    }

    /**
     * 계약상태이력 조회
     */
    @GetMapping("/{insuranceCompanyCode}/{policyNumber}/status-history")
    public ResponseContractStatusHistoryPage getStatusHistories(
            @PathVariable String insuranceCompanyCode,
            @PathVariable String policyNumber) {

        return contractService.findStatusHistoriesResponse(insuranceCompanyCode, policyNumber);
    }

    /**
     * 계약마스터_배서_GA 조회
     */
    @GetMapping("/{insuranceCompanyCode}/{policyNumber}/endorsements")
    public ResponseContractMasterEndorsementPage getEndorsements(
            @PathVariable String insuranceCompanyCode,
            @PathVariable String policyNumber) {

        return contractService.findEndorsementsResponse(insuranceCompanyCode, policyNumber);
    }

    /**
     * 계약마스터_배서_GA 조회 (계약코드 기준)
     */
    @GetMapping("/ga/{contractCode}/endorsements")
    public ResponseContractMasterEndorsementPage getEndorsementsByContractCode(
            @PathVariable Integer contractCode) {

        return contractService.findEndorsementsByContractCodeResponse(contractCode);
    }

    /**
     * 쉐어목록 조회 (계약등록 사업단 - 상세 내 쉐어탭)
     */
    @GetMapping("/ga/{contractCode}/shares")
    public ResponseCommissionShareHolderPage getSharesByContractCode(
            @PathVariable Integer contractCode) {

        return contractService.searchSharesByContractCodeResponse(contractCode);
    }

    // ===== 임시 디버그 엔드포인트 (분석 후 삭제) =====
    @GetMapping("/debug/closing-employee")
    public java.util.Map<String, Object> debugClosingEmployee(
            @RequestParam String performanceMonth,
            @RequestParam String employeeCodes) {
        String[] codes = employeeCodes.split(",");
        java.util.List<String> codeList = java.util.Arrays.asList(codes);
        var employees = contractService.debugGetClosingEmployees(performanceMonth, codeList);
        java.util.Map<String, Object> result = new java.util.LinkedHashMap<>();
        result.put("total", employees.size());
        result.put("notFound", codeList.size() - employees.size());
        result.put("employees", employees);
        return result;
    }

    /**
     * 납입이력 조회 (계약등록 사업단 - 상세 내 납입탭)
     */
    @GetMapping("/ga/payment-history")
    public ResponsePaymentHistoryPage getPaymentHistory(
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String policyNumber) {

        return contractService.searchPaymentHistoryResponse(insuranceCompanyCode, policyNumber);
    }
}
