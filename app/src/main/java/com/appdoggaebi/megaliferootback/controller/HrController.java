package com.appdoggaebi.megaliferootback.controller;

import com.appdoggaebi.megaliferootback.hr.domain.response.*;
import com.appdoggaebi.megaliferootback.hr.service.AgentCodeService;
import com.appdoggaebi.megaliferootback.hr.service.EmployeeService;
import com.appdoggaebi.megaliferootback.hr.service.OrganizationService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/hr")
@Slf4j
public class HrController {

    private final EmployeeService employeeService;
    private final OrganizationService organizationService;
    private final AgentCodeService agentCodeService;

    // ── Employee endpoints ──

    @GetMapping("/employees")
    public ResponseEmployeePage getEmployees(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String employmentType,
            @RequestParam(required = false) String joinType,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String businessUnitCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String channel) {
        return employeeService.findAllResponse(storeCode, employeeName, employeeCode,
                employmentType, joinType, headquartersCode, businessUnitCode, branchCode, channel);
    }

    @GetMapping("/employees/{employeeCode}")
    public ResponseEmployee getEmployee(@PathVariable String employeeCode) {
        return employeeService.findByEmployeeCodeResponse(employeeCode);
    }

    @GetMapping("/employees/status")
    public ResponseEmployeePage getEmployeeStatus(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String businessUnitCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String employmentType,
            @RequestParam(required = false) String resignedYn) {
        return employeeService.findEmployeeStatusResponse(storeCode, headquartersCode,
                businessUnitCode, branchCode, employmentType, resignedYn);
    }

    // ── Organization endpoints ──

    @GetMapping("/organizations")
    public ResponseStoreMasterPage getOrganizations(
            @RequestParam(required = false) String directStoreCode) {
        if (directStoreCode != null) {
            return organizationService.findByParentStoreCodeResponse(directStoreCode);
        }
        return organizationService.getOrgTreeResponse();
    }

    @GetMapping("/organizations/stores")
    public ResponseStoreMasterPage getStores(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String storeName,
            @RequestParam(required = false) String storeClassification,
            @RequestParam(required = false) String companyCode,
            @RequestParam(required = false) String channel,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String businessUnitCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String useYn) {
        return organizationService.findStoresResponse(storeCode, storeName, storeClassification,
                companyCode, channel, headquartersCode, businessUnitCode, branchCode, useYn);
    }

    @GetMapping("/organizations/stores/{storeCode}")
    public ResponseStoreMaster getStore(@PathVariable String storeCode) {
        return organizationService.findByStoreCodeResponse(storeCode);
    }

    // ── Agent Code endpoints ──

    @GetMapping("/agent-codes")
    public ResponseEmployeeUserInfoPage getAgentCodes(
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String agentCode,
            @RequestParam(required = false) String settlementStoreCode) {
        return agentCodeService.findAgentCodesResponse(employeeCode, insuranceCompanyCode,
                agentCode, settlementStoreCode);
    }
}
