package com.appdoggaebi.megaliferootback.hr.controller;

import com.appdoggaebi.megaliferootback.hr.domain.dto.Dto0_AssociationBranchStatus;
import com.appdoggaebi.megaliferootback.hr.domain.dto.Dto1_BranchGSApplication;
import com.appdoggaebi.megaliferootback.hr.domain.dto.Dto0_ContactNetwork;
import com.appdoggaebi.megaliferootback.hr.domain.response.*;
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
     * - closedYn: 폐쇄조직포함 (T=포함, N/null=폐쇄제외)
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
            @RequestParam(required = false) String closedYn,
            @PageableDefault(size = 20) Pageable pageable) {

        return organizationService.findStoresResponse(
                storeCode, storeName, storeClassification, companyCode,
                channel, headquartersCode, businessUnitCode, branchCode, useYn, closedYn, pageable);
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
     * 정보변경이력 조회 (SY_점포정보변경이력)
     */
    @GetMapping("/info-change-history")
    public ResponseGenericPage<?> getStoreInfoChangeHistory(
            @RequestParam String storeCode) {
        return organizationService.findStoreInfoChangeHistoryResponse(storeCode);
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
     * 보험사지점코드관리(본사) 조회
     */
    @GetMapping("/insurance-branch-codes")
    public ResponseInsuranceBranchCodePage getInsuranceBranchCodes(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String closedYn) {

        return organizationService.findInsuranceBranchCodesResponse(storeCode, insuranceCompanyCode, closedYn);
    }

    /**
     * 지점연락망 조회 (insaorg:OrgCmpPgm_s)
     */
    @GetMapping("/branch-contacts")
    public ResponseGenericPage<Dto0_ContactNetwork.Branch> getBranchContactNetwork(
            @RequestParam(required = false) String storeCode) {
        return organizationService.findBranchContactNetworkResponse(storeCode);
    }

    /**
     * 사업단연락망 조회 (insaorg:OrgCmpPgm_s1)
     */
    @GetMapping("/business-unit-contacts")
    public ResponseGenericPage<Dto0_ContactNetwork.BusinessUnit> getBusinessUnitContactNetwork(
            @RequestParam(required = false) String storeCode) {
        return organizationService.findBusinessUnitContactNetworkResponse(storeCode);
    }

    /**
     * 개설/변경/폐점 신청 조회 (insaorg:OrgRequestPgm_s)
     */
    @GetMapping("/gs-applications")
    public ResponseGenericPage<Dto1_BranchGSApplication> getBranchGSApplications(
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String applicationYear,
            @RequestParam(required = false) String applicationMonth,
            @RequestParam(required = false) String applicationInstallment) {
        return organizationService.findBranchGSApplicationResponse(
                headquartersCode, branchCode, applicationYear, applicationMonth, applicationInstallment);
    }

    /**
     * 협회 지점현황 조회 (insaorg:OrgCmpPgm_HYList)
     */
    @GetMapping("/association-branches")
    public ResponseGenericPage<Dto0_AssociationBranchStatus> getAssociationBranchStatus(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String associationRegisteredYn) {
        return organizationService.findAssociationBranchStatusResponse(storeCode, associationRegisteredYn);
    }
}
