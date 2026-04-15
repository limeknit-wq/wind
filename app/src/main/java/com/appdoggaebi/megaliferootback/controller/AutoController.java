package com.appdoggaebi.megaliferootback.controller;

import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoBGGJ;
import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoContractMaster;
import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoEndorsement;
import com.appdoggaebi.megaliferootback.auto.domain.response.*;
import com.appdoggaebi.megaliferootback.auto.service.AutoCompareService;
import com.appdoggaebi.megaliferootback.auto.service.AutoContractService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/auto")
@Slf4j
public class AutoController {

    private final AutoContractService autoContractService;
    private final AutoCompareService autoCompareService;

    // ── Contract endpoints ──

    @GetMapping("/contracts")
    public ResponseAutoContractMasterPage getContracts(
            @RequestParam(required = false) String org,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String contractor,
            @RequestParam(required = false) String insured) {
        return autoContractService.findContractsResponse(org, contractDateFrom, contractDateTo,
                insuranceCompanyCode, status, contractor, insured);
    }

    @GetMapping("/contracts/{id}")
    public ResponseAutoContractMaster getContract(@PathVariable Long id) {
        return autoContractService.findContractByIdResponse(id);
    }

    @PostMapping("/contracts")
    public ResponseAutoContractMaster registerContract(@RequestBody AutoContractMaster contract) {
        return autoContractService.registerContractResponse(contract);
    }

    @GetMapping("/contracts/expiry")
    public ResponseAutoContractMasterPage getExpiryContracts(
            @RequestParam String endDateFrom,
            @RequestParam String endDateTo,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String contractor) {
        return autoContractService.findExpiryContractsResponse(endDateFrom, endDateTo);
    }

    @GetMapping("/contracts/{contractId}/endorsements")
    public ResponseAutoEndorsementPage getEndorsements(@PathVariable Long contractId) {
        return autoContractService.findEndorsementsResponse(contractId);
    }

    @PostMapping("/contracts/{contractId}/endorsements")
    public ResponseAutoEndorsement registerEndorsement(
            @PathVariable Long contractId,
            @RequestBody AutoEndorsement endorsement) {
        return autoContractService.registerEndorsementResponse(endorsement);
    }

    // ── Compare endpoints ──

    @GetMapping("/compare")
    public ResponseAutoBGGJPage getCompareList(
            @RequestParam(required = false) String vehicleNumber,
            @RequestParam(required = false) String insuredName,
            @RequestParam(required = false) String collectionEmployeeCode) {
        return autoCompareService.findCompareListResponse(vehicleNumber, insuredName, collectionEmployeeCode);
    }

    @PostMapping("/compare")
    public ResponseAutoBGGJ registerCompare(@RequestBody AutoBGGJ autoBGGJ) {
        return autoCompareService.registerCompareResponse(autoBGGJ);
    }
}
