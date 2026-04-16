package com.appdoggaebi.megaliferootback.hr.controller;

import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseInsuranceBranchCodePage;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseStoreChangeHistoryPage;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseStoreDPHistoryPage;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseStoreMaster;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseStoreMasterPage;
import com.appdoggaebi.megaliferootback.hr.service.OrganizationService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/hr/organizations")
@Slf4j
public class OrganizationController {

    private final OrganizationService organizationService;

    /**
     * 조직 목록/트리 조회
     * - 파라미터 없으면 사용중인 전체 조직 트리 반환
     * - directStoreCode 있으면 해당 상위 점포의 하위 조직 반환
     */
    @GetMapping
    public ResponseStoreMasterPage getOrganizations(
            @RequestParam(required = false) String directStoreCode) {

        if (directStoreCode != null && !directStoreCode.isEmpty()) {
            return organizationService.findByParentStoreCodeResponse(directStoreCode);
        } else {
            return organizationService.getOrgTreeResponse();
        }
    }

    /**
     * 점포 목록 조회 (필터 조건 적용)
     */
    @GetMapping("/stores")
    public ResponseStoreMasterPage getStores(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String storeName,
            @RequestParam(required = false) String storeClassification,
            @RequestParam(required = false) String companyCode,
            @RequestParam(required = false) String channel,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String businessUnitCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String useYn,
            @PageableDefault(size = 20) Pageable pageable) {

        return organizationService.findStoresResponse(
                storeCode, storeName, storeClassification, companyCode,
                channel, headquartersCode, businessUnitCode, branchCode, useYn, pageable);
    }

    /**
     * 점포 상세 조회 (점포코드)
     */
    @GetMapping("/stores/{storeCode}")
    public ResponseStoreMaster getStore(@PathVariable String storeCode) {
        return organizationService.findByStoreCodeResponse(storeCode);
    }

    /**
     * 점포변경이력(조직변경이력) 조회
     */
    @GetMapping("/change-history")
    public ResponseStoreChangeHistoryPage getStoreChangeHistory(
            @RequestParam String storeCode) {
        return organizationService.findStoreChangeHistoryResponse(storeCode);
    }

    /**
     * 조직대표이력 조회
     */
    @GetMapping("/dp-history")
    public ResponseStoreDPHistoryPage getStoreDPHistory(
            @RequestParam String storeCode) {
        return organizationService.findStoreDPHistoryResponse(storeCode);
    }

    /**
     * 보험사지점코드 조회
     */
    @GetMapping("/insurance-branch-codes")
    public ResponseInsuranceBranchCodePage getInsuranceBranchCodes(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String insuranceCompanyCode,
            @PageableDefault(size = 20) Pageable pageable) {

        return organizationService.findInsuranceBranchCodesResponse(storeCode, insuranceCompanyCode, pageable);
    }
}
