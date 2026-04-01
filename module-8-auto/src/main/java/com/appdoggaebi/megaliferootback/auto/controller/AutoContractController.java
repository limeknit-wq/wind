package com.appdoggaebi.megaliferootback.auto.controller;

import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoContractMaster;
import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoEndorsement;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoContractMaster;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoContractMasterPage;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoEndorsement;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoEndorsementPage;
import com.appdoggaebi.megaliferootback.auto.service.AutoContractService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/auto/contracts")
@Slf4j
public class AutoContractController {

    private final AutoContractService autoContractService;

    /**
     * 자동차 계약현황 목록 조회
     * - 조직, 계약일자(from/to), 보험사코드, 계약상태, 계약자명, 피보험자명
     */
    @GetMapping
    public ResponseAutoContractMasterPage getContracts(
            @RequestParam(required = false) String org,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String contractor,
            @RequestParam(required = false) String insured) {

        return autoContractService.findContractsResponse(
                org, contractDateFrom, contractDateTo,
                insuranceCompanyCode, status, contractor, insured);
    }

    /**
     * 자동차 계약 상세 조회
     */
    @GetMapping("/{id}")
    public ResponseAutoContractMaster getContract(@PathVariable Long id) {
        return autoContractService.findContractByIdResponse(id);
    }

    /**
     * 자동차 계약 등록
     */
    @PostMapping
    public ResponseAutoContractMaster registerContract(@RequestBody AutoContractMaster contract) {
        return autoContractService.registerContractResponse(contract);
    }

    /**
     * 만기 목록 조회
     */
    @GetMapping("/expiry")
    public ResponseAutoContractMasterPage getExpiryContracts(
            @RequestParam String endDateFrom,
            @RequestParam String endDateTo) {

        return autoContractService.findExpiryContractsResponse(endDateFrom, endDateTo);
    }

    /**
     * 배서 목록 조회 (계약번호별)
     */
    @GetMapping("/{id}/endorsements")
    public ResponseAutoEndorsementPage getEndorsements(@PathVariable Long id) {
        return autoContractService.findEndorsementsResponse(id);
    }

    /**
     * 배서 등록
     */
    @PostMapping("/{id}/endorsements")
    public ResponseAutoEndorsement registerEndorsement(
            @PathVariable Long id,
            @RequestBody AutoEndorsement endorsement) {
        return autoContractService.registerEndorsementResponse(endorsement);
    }
}
