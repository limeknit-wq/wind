package com.appdoggaebi.megaliferootback.auto.controller;

import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoContractMaster;
import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoEndorsement;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoContractMaster;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoContractMasterPage;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoContractViewPage;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoEndorsement;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoEndorsementPage;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoPaymentEndorsementPage;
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
     * 자동차 계약현황 목록 조회 (기존 - JPA Specification)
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
     * 자동차 계약 목록 조회 (JOIN 포함 - 사원명, 점포명)
     * 계약등록, 계약현황 페이지에서 사용
     */
    @GetMapping("/view")
    public ResponseAutoContractViewPage getContractViews(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String org,
            @RequestParam(required = false) String dateType,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String contractor,
            @RequestParam(required = false) String insured,
            @RequestParam(required = false) String vehicleNumber,
            @RequestParam(required = false) String vehicleCategory,
            @RequestParam(required = false) String insuranceType,
            @RequestParam(required = false) Long contractNumber,
            @RequestParam(required = false) String employeeType) {

        String orgCode = (storeCode != null && !storeCode.isEmpty()) ? storeCode : org;
        return autoContractService.findContractViewsResponse(
                orgCode, dateType, contractDateFrom, contractDateTo,
                insuranceCompanyCode, status, contractor, insured,
                vehicleNumber, vehicleCategory, insuranceType, contractNumber,
                employeeType);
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
     * 수납/배서현황 통합 조회 (수납 + 배서 UNION)
     */
    @GetMapping("/payment-endorsements")
    public ResponseAutoPaymentEndorsementPage getPaymentEndorsements(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String dateFrom,
            @RequestParam(required = false) String dateTo,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String paymentType,
            @RequestParam(required = false) String employeeType) {
        return autoContractService.findPaymentEndorsementsResponse(
                storeCode, dateFrom, dateTo, insuranceCompanyCode, paymentType, employeeType);
    }

    /**
     * 배서 전체 목록 조회 (수납,배서현황 페이지 - 구버전)
     */
    @GetMapping("/endorsements")
    public ResponseAutoEndorsementPage getAllEndorsements(
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String endorsementType,
            @RequestParam(required = false) String dateFrom,
            @RequestParam(required = false) String dateTo,
            @RequestParam(required = false) String contractor) {
        return autoContractService.findAllEndorsementsResponse(
                insuranceCompanyCode, endorsementType, dateFrom, dateTo, contractor);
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
