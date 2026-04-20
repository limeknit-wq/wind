package com.appdoggaebi.megaliferootback.contract.controller;

import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMasterGaPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMasterPage;
import com.appdoggaebi.megaliferootback.contract.service.ContractClosingService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/contract/closing")
@Slf4j
public class ContractClosingController {

    private final ContractClosingService contractClosingService;

    /**
     * 신계약마감 조회 - 계약마스터 기준
     */
    @GetMapping("/new-contract")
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

    /**
     * 신계약마감 조회 - 계약마스터_GA 기준
     */
    @GetMapping("/new-contract/ga")
    public ResponseContractMasterGaPage getNewContractClosingGa(
            @RequestParam(required = false) String partnerCompany,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String recruitEmployeeCode,
            @RequestParam(required = false) String contractType,
            @RequestParam(required = false) String insuranceTypeCode,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String contractorName,
            @RequestParam(required = false) String insuredName,
            @RequestParam(required = false) String storeCode,
            @PageableDefault(size = 20) Pageable pageable) {

        return contractClosingService.searchNewContractClosingGaResponse(
                partnerCompany, contractDateFrom, contractDateTo,
                contractStatus, recruitEmployeeCode,
                contractType, insuranceTypeCode,
                policyNumber, contractorName, insuredName,
                storeCode,
                pageable);
    }
}
