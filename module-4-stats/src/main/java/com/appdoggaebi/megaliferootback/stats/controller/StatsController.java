package com.appdoggaebi.megaliferootback.stats.controller;

import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMasterPage;
import com.appdoggaebi.megaliferootback.contract.service.ContractService;
import com.appdoggaebi.megaliferootback.stats.domain.dto.*;
import com.appdoggaebi.megaliferootback.stats.service.StatsService;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/stats")
@Slf4j
public class StatsController {

    private final StatsService statsService;
    private final ContractService contractService;
    private final ClosingDataCacheService closingDataCacheService;

    /**
     * 영업일보(인별,조직) - ContractService 위임, 집계는 프론트에서 처리
     * bonsa(본사DATA) → managementMode='1'(수금사원), saeobdan(사업단DATA) → managementMode='2'(모집사원)
     */
    @GetMapping("/daily-report/contracts")
    public List<Dto0_ContractMaster> getDailyReportContracts(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String contractType,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String dataSource) {

        // 수금사원(1) 고정
        String managementMode = "1";

        // insurerType → insurerCode prefix 변환 (생보=ISR1, 손보=ISR2)
        String resolvedInsurerCode = insurerCode;
        if ((resolvedInsurerCode == null || resolvedInsurerCode.isEmpty()) && insurerType != null) {
            if ("생보".equals(insurerType)) resolvedInsurerCode = "ISR1";
            else if ("손보".equals(insurerType)) resolvedInsurerCode = "ISR2";
        }

        // employeeCode → 본사DATA=수금사원, 사업단DATA=모집사원
        String recruitEmpCode = "saeobdan".equals(dataSource) ? employeeCode : null;
        String collectionEmpCode = "saeobdan".equals(dataSource) ? null : employeeCode;

        Pageable pageable = PageRequest.of(0, Integer.MAX_VALUE);

        ResponseContractMasterPage resp = contractService.searchContractsResponse(
                resolvedInsurerCode,    // insuranceCompanyCode
                null,                   // policyNumber
                contractDateFrom,       // contractDateFrom
                contractDateTo,         // contractDateTo
                "C01",                  // contractStatus (유지 계약만)
                null,                   // contractorName
                null,                   // insuredName
                recruitEmpCode,         // recruitEmployeeCode
                collectionEmpCode,      // collectionEmployeeCode
                contractType,           // contractType (장기/일반)
                null,                   // insuranceTypeCode
                null,                   // productGroup
                storeCode,              // storeCode
                null,                   // collectionStatus
                null,                   // contractTransferType
                paymentMethod,          // paymentMethod
                null,                   // lastPaymentMonthFrom
                null,                   // lastPaymentMonthTo
                managementMode,         // managementMode
                null,                   // employeeStatus
                false,                  // includeClosedDismissed
                pageable);

        return resp.getContent() != null ? resp.getContent() : Collections.emptyList();
    }

    // ========== Aggregated Endpoints (서버 집계) ==========

    /**
     * 월별업적현황 - 서버 집계
     */
    @GetMapping("/monthly-performance/aggregated")
    public List<Dto4_MonthlyPerformance> getMonthlyPerformanceAggregated(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String productType,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String dataSource) {

        return statsService.getMonthlyPerformance(storeCode, contractDateFrom, contractDateTo,
                insurerCode, insurerType, productType, contractStatus, null, paymentMethod, employeeCode, dataSource);
    }

    /**
     * 보험사별현황 - 서버 집계
     */
    @GetMapping("/insurance-status/aggregated")
    public List<Dto3_InsuranceStatus> getInsuranceStatusAggregated(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String productType,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String employmentType,
            @RequestParam(required = false) String dataSource) {

        return statsService.getInsuranceStatus(storeCode, contractDateFrom, contractDateTo,
                insurerCode, insurerType, contractStatus, paymentMethod, productType, employeeCode, employmentType, dataSource);
    }

    /**
     * 부서별업적순위 - 서버 집계
     */
    @GetMapping("/dept-ranking/aggregated")
    public List<Dto5_DeptRanking> getDeptRankingAggregated(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String productType,
            @RequestParam(required = false) String queryType,
            @RequestParam(required = false) String rankingType,
            @RequestParam(required = false) String dataSource) {

        return statsService.getDeptRanking(storeCode, contractDateFrom, contractDateTo,
                insurerCode, insurerType, contractStatus, paymentMethod, productType, dataSource);
    }

    /**
     * 보험사별실적순위 - 서버 집계
     */
    @GetMapping("/insurance-ranking/aggregated")
    public List<Map<String, Object>> getInsuranceRankingAggregated(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String dataSource,
            @RequestParam(required = false) String rankingType) {

        return statsService.aggregateInsuranceRanking(storeCode, performanceMonth, dataSource, rankingType);
    }

    /**
     * 영업일보 - 서버 집계
     */
    @GetMapping("/daily-report/aggregated")
    public List<Map<String, Object>> getDailyReportAggregated(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String contractType,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String dataSource) {

        return statsService.aggregateDailyReport(storeCode, contractDateFrom, contractDateTo,
                contractType, insurerType, insurerCode, paymentMethod, employeeCode, dataSource);
    }

    /**
     * 업적총괄 - 계약 + 재적사원 조회 → 서버 집계 후 반환
     * bonsa(본사DATA) → managementMode='1'(수금사원), saeobdan(사업단DATA) → managementMode='2'(모집사원)
     */
    @GetMapping("/performance-summary")
    public List<Map<String, Object>> getPerformanceSummary(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String orgLevel,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String employmentType,
            @RequestParam(required = false) String productType,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String includeSubOrg,
            @RequestParam(required = false) String dataSource) {

        return statsService.aggregatePerformanceSummaryFromContracts(
                storeCode, contractDateFrom, contractDateTo,
                insurerCode, insurerType, orgLevel,
                contractStatus, employmentType, productType,
                paymentMethod, employeeCode, employeeName,
                includeSubOrg, dataSource);
    }

    /**
     * 조직 소속 사원 목록 (재적인원 계산용)
     * performanceMonth 지정 시 해당 월도의 SY_마감_사원마스터 DB 조회.
     * performanceMonth 미지정 시 최신 캐시 사용.
     * 프론트에서 계약 데이터와 크로스체크하여 가동인원/가동율 계산.
     */
    @GetMapping("/org-employees")
    public List<Map<String, String>> getOrgEmployees(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String performanceMonth) {

        List<SyClosingEmployeeMaster> employees;

        if (performanceMonth != null && !performanceMonth.isEmpty()) {
            // 특정 월도의 SY_마감_사원마스터 DB 조회
            if (storeCode != null && !storeCode.isEmpty()) {
                employees = closingDataCacheService.getOrgEmployeesForMonth(storeCode, performanceMonth);
            } else {
                // storeCode 없으면 해당 월도 전체 재직 사원
                employees = closingDataCacheService.getOrgEmployeesForMonth("0000000010", performanceMonth);
            }
        } else {
            // performanceMonth 없으면 최신 캐시 사용 (기존 로직)
            Set<String> empCodes;
            if (storeCode != null && !storeCode.isEmpty()) {
                empCodes = closingDataCacheService.getOrgEmployeeCodes(storeCode, false);
            } else {
                empCodes = new HashSet<>();
                for (Map.Entry<String, SyClosingEmployeeMaster> entry : closingDataCacheService.getEmployeeMap().entrySet()) {
                    if (closingDataCacheService.isActive(entry.getKey())) {
                        empCodes.add(entry.getKey());
                    }
                }
            }
            employees = new ArrayList<>(empCodes.size());
            for (String code : empCodes) {
                SyClosingEmployeeMaster e = closingDataCacheService.getEmployee(code);
                if (e != null) employees.add(e);
            }
        }

        List<Map<String, String>> result = new ArrayList<>(employees.size());
        for (SyClosingEmployeeMaster e : employees) {
            Map<String, String> m = new LinkedHashMap<>(7);
            m.put("employeeCode", e.getEmployeeCode());
            m.put("employeeName", e.getEmployeeName());
            m.put("buName", e.getBusinessUnitName());
            m.put("hqName", e.getHeadquartersName());
            m.put("brName", e.getSubBranchName());
            m.put("ctName", e.getName());      // 센터명
            m.put("tmName", e.getTeamName());
            result.add(m);
        }
        return result;
    }
}
