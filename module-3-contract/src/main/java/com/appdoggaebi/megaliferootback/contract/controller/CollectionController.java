package com.appdoggaebi.megaliferootback.contract.controller;

import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseCollectionInfoPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseCollectionNumberManagementPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractSGMasterPage;
import com.appdoggaebi.megaliferootback.contract.service.CollectionService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/contract/collections")
@Slf4j
public class CollectionController {

    private final CollectionService collectionService;

    /**
     * 수금계약조회 - 수납정보 목록 조회
     */
    @GetMapping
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

    /**
     * 수금마스터 조회
     */
    @GetMapping("/masters")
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

    /**
     * 수금마스터 단건 조회 (보험사코드 + 증권번호)
     */
    @GetMapping("/masters/{insuranceCompanyCode}/{policyNumber}")
    public ResponseContractSGMasterPage getCollectionMasterByPolicy(
            @PathVariable String insuranceCompanyCode,
            @PathVariable String policyNumber) {

        return collectionService.findCollectionMasterByPolicyResponse(insuranceCompanyCode, policyNumber);
    }

    /**
     * 증번관리 목록 조회
     */
    @GetMapping("/number-management")
    public ResponseCollectionNumberManagementPage getCollectionNumbers(
            @RequestParam(required = false) String performanceMonth) {

        return collectionService.findCollectionNumbersResponse(performanceMonth);
    }
}
