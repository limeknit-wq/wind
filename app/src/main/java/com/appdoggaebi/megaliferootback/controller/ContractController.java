package com.appdoggaebi.megaliferootback.controller;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import com.appdoggaebi.megaliferootback.contract.domain.response.*;
import com.appdoggaebi.megaliferootback.contract.service.CollectionService;
import com.appdoggaebi.megaliferootback.contract.service.ContractClosingService;
import com.appdoggaebi.megaliferootback.contract.service.ContractService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/contract")
@Slf4j
public class ContractController {

    private final ContractService contractService;
    private final CollectionService collectionService;
    private final ContractClosingService contractClosingService;

    // ── Contract endpoints ──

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
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "50") int size) {
        Pageable pageable = PageRequest.of(page, size);
        return contractService.searchContractsResponse(insuranceCompanyCode, policyNumber,
                contractDateFrom, contractDateTo, contractStatus, contractorName, insuredName,
                recruitEmployeeCode, collectionEmployeeCode, contractType, insuranceTypeCode,
                productGroup, pageable);
    }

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
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "50") int size) {
        Pageable pageable = PageRequest.of(page, size);
        return contractService.searchContractsGaResponse(partnerCompany, policyNumber,
                contractDateFrom, contractDateTo, contractStatus, contractor, insured,
                recruitEmployeeCode, collectionEmployeeCode, contractType, insuranceTypeCode,
                productCategory, pageable);
    }

    @GetMapping("/contracts/{insuranceCompanyCode}/{policyNumber}")
    public ResponseContractMaster getContract(
            @PathVariable String insuranceCompanyCode,
            @PathVariable String policyNumber) {
        return contractService.findByContractIdResponse(insuranceCompanyCode, policyNumber);
    }

    @GetMapping("/contracts/ga/{contractCode}")
    public ResponseContractMasterGa getContractGa(@PathVariable Integer contractCode) {
        return contractService.findGaByContractCodeResponse(contractCode);
    }

    @PostMapping("/contracts")
    public ResponseContractMaster registerContract(@RequestBody ContractMaster contractMaster) {
        return contractService.registerContractResponse(contractMaster);
    }

    @PostMapping("/contracts/ga")
    public ResponseContractMasterGa registerContractGa(@RequestBody ContractMasterGa contractMasterGa) {
        return contractService.registerContractGaResponse(contractMasterGa);
    }

    @GetMapping("/contracts/{insuranceCompanyCode}/{policyNumber}/status-history")
    public ResponseContractStatusHistoryPage getStatusHistories(
            @PathVariable String insuranceCompanyCode,
            @PathVariable String policyNumber) {
        return contractService.findStatusHistoriesResponse(insuranceCompanyCode, policyNumber);
    }

    @GetMapping("/contracts/{insuranceCompanyCode}/{policyNumber}/endorsements")
    public ResponseContractMasterEndorsementPage getEndorsements(
            @PathVariable String insuranceCompanyCode,
            @PathVariable String policyNumber) {
        return contractService.findEndorsementsResponse(insuranceCompanyCode, policyNumber);
    }

    @GetMapping("/contracts/ga/{contractCode}/endorsements")
    public ResponseContractMasterEndorsementPage getEndorsementsByContractCode(
            @PathVariable Integer contractCode) {
        return contractService.findEndorsementsByContractCodeResponse(contractCode);
    }

    // ── Collection endpoints ──

    @GetMapping("/collections")
    public ResponseCollectionInfoPage getCollections(
            @RequestParam(required = false) String insuranceCompany,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String collectionDateFrom,
            @RequestParam(required = false) String collectionDateTo,
            @RequestParam(required = false) String recruitEmployeeCode,
            @RequestParam(required = false) String collectionEmployeeCode,
            @RequestParam(required = false) String collectionStatus,
            @RequestParam(required = false) String contractor,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "50") int size) {
        Pageable pageable = PageRequest.of(page, size);
        return collectionService.searchCollectionsResponse(insuranceCompany, policyNumber,
                employeeCode, collectionDateFrom, collectionDateTo, recruitEmployeeCode,
                collectionEmployeeCode, collectionStatus, contractor, pageable);
    }

    @GetMapping("/collections/masters")
    public ResponseContractSGMasterPage getCollectionMasters(
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String contractorName,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String dateFrom,
            @RequestParam(required = false) String dateTo,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "50") int size) {
        Pageable pageable = PageRequest.of(page, size);
        return collectionService.searchCollectionMastersResponse(insuranceCompanyCode, policyNumber,
                contractorName, contractStatus, dateFrom, dateTo, pageable);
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

    // ── Contract Closing endpoints ──

    @GetMapping("/closing/new-contract")
    public ResponseContractMasterPage getNewContractClosing(
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String recruitEmployeeCode,
            @RequestParam(required = false) String contractType,
            @RequestParam(required = false) String insuranceTypeCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "50") int size) {
        Pageable pageable = PageRequest.of(page, size);
        return contractClosingService.searchNewContractClosingResponse(insuranceCompanyCode,
                contractDateFrom, contractDateTo, contractStatus, recruitEmployeeCode,
                contractType, insuranceTypeCode, pageable);
    }

    @GetMapping("/closing/new-contract/ga")
    public ResponseContractMasterGaPage getNewContractClosingGa(
            @RequestParam(required = false) String partnerCompany,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String recruitEmployeeCode,
            @RequestParam(required = false) String contractType,
            @RequestParam(required = false) String insuranceTypeCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "50") int size) {
        Pageable pageable = PageRequest.of(page, size);
        return contractClosingService.searchNewContractClosingGaResponse(partnerCompany,
                contractDateFrom, contractDateTo, contractStatus, recruitEmployeeCode,
                contractType, insuranceTypeCode, pageable);
    }

    // ── Data Upload endpoints ──

    @GetMapping("/data-upload/status")
    public ResponseContractDOTUploadStatus2Page getUploadStatus() {
        return contractClosingService.findAllUploadStatusResponse();
    }
}
