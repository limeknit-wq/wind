package com.appdoggaebi.megaliferootback.stats.controller;

import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMasterPage;
import com.appdoggaebi.megaliferootback.contract.service.ContractService;
import com.appdoggaebi.megaliferootback.stats.domain.response.*;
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

import java.util.*;;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/stats")
@Slf4j
public class StatsController {

    private final StatsService statsService;
    private final ContractService contractService;
    private final ClosingDataCacheService closingDataCacheService;

    /**
     * 영업일보 (본사/사업단) - Daily sales report (legacy)
     */
    @GetMapping("/daily-report")
    public ResponseDailyReportPage getDailyReport(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String insuranceType,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String orgLevel) {

        return statsService.getDailyReportResponse(
                storeCode, contractDateFrom, contractDateTo, insuranceType, insuranceCompanyCode, orgLevel);
    }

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

    /**
     * 보험사별 현황 - Insurance company status
     */
    @GetMapping("/insurance-status")
    public ResponseInsuranceStatusPage getInsuranceStatus(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String orgLevel,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String employmentType,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String productType,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String includeSubOrg,
            @RequestParam(required = false) String dataSource) {

        return statsService.getInsuranceStatusResponse(storeCode, contractDateFrom, contractDateTo, insurerCode,
                insurerType, orgLevel, contractStatus, employmentType, paymentMethod, productType, employeeCode, includeSubOrg, dataSource);
    }

    /**
     * 부서별 순위 - Department ranking
     */
    @GetMapping("/dept-ranking")
    public ResponseDeptRankingPage getDeptRanking(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String rankingType,
            @RequestParam(required = false) String queryType,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String productType,
            @RequestParam(required = false) String dataSource) {

        return statsService.getDeptRankingResponse(storeCode, contractDateFrom, contractDateTo, insurerCode,
                insurerType, rankingType, queryType, contractStatus, paymentMethod, productType, dataSource);
    }


    /**
     * 보험사별 실적순위 - ContractService 위임, 집계는 프론트에서 처리
     * performanceMonth(YYYYMM) → 전월01~당월말 범위로 계약 조회 (contractStatus=null, 프론트에서 분리)
     */
    @GetMapping("/insurance-ranking/contracts")
    public List<Dto0_ContractMaster> getInsuranceRankingContracts(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String dataSource) {

        if (performanceMonth == null || performanceMonth.length() < 6) return Collections.emptyList();

        // performanceMonth=YYYYMM → 전월01~당월말
        int year = Integer.parseInt(performanceMonth.substring(0, 4));
        int month = Integer.parseInt(performanceMonth.substring(4, 6));

        // 전월 계산
        int prevYear = month == 1 ? year - 1 : year;
        int prevMonth = month == 1 ? 12 : month - 1;
        String prevFrom = String.format("%04d%02d01", prevYear, prevMonth);

        // 당월 마지막 날
        java.time.YearMonth ym = java.time.YearMonth.of(year, month);
        String currentTo = performanceMonth + String.format("%02d", ym.lengthOfMonth());

        // 수금사원(1) 기본
        String managementMode = "1";

        Pageable pageable = PageRequest.of(0, Integer.MAX_VALUE);

        ResponseContractMasterPage resp = contractService.searchContractsResponse(
                null,               // insuranceCompanyCode (전체)
                null,               // policyNumber
                prevFrom,           // contractDateFrom (전월 1일)
                currentTo,          // contractDateTo (당월 말일)
                null,               // contractStatus (전체 — 프론트에서 당월/전월 분리)
                null,               // contractorName
                null,               // insuredName
                null,               // recruitEmployeeCode
                null,               // collectionEmployeeCode
                null,               // contractType
                null,               // insuranceTypeCode
                null,               // productGroup
                storeCode,          // storeCode
                null,               // collectionStatus
                null,               // contractTransferType
                null,               // paymentMethod
                null,               // lastPaymentMonthFrom
                null,               // lastPaymentMonthTo
                managementMode,     // managementMode
                null,               // employeeStatus
                false,              // includeClosedDismissed
                pageable);

        return resp.getContent() != null ? resp.getContent() : Collections.emptyList();
    }

    /**
     * 월별 실적 - Monthly performance
     */
    @GetMapping("/monthly-performance")
    public ResponseMonthlyPerformancePage getMonthlyPerformance(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String productType,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String employmentType,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String dataSource) {

        return statsService.getMonthlyPerformanceResponse(storeCode, contractDateFrom, contractDateTo, insurerCode,
                insurerType, productType, contractStatus, employmentType, paymentMethod, employeeCode, dataSource);
    }

    /**
     * 업적총괄 - ContractService 위임, 집계는 프론트에서 처리
     * bonsa(본사DATA) → managementMode='1'(수금사원), saeobdan(사업단DATA) → managementMode='2'(모집사원)
     */
    @GetMapping("/performance-summary")
    public List<Dto0_ContractMaster> getPerformanceSummary(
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

        // insurerType → insurerCode prefix 변환 (생보=ISR1, 손보=ISR2)
        String resolvedInsurerCode = insurerCode;
        if ((resolvedInsurerCode == null || resolvedInsurerCode.isEmpty()) && insurerType != null) {
            if ("생보".equals(insurerType)) resolvedInsurerCode = "ISR1";
            else if ("손보".equals(insurerType)) resolvedInsurerCode = "ISR2";
        }

        // managementMode: bonsa=수금(1), saeobdan=모집(2)
        String managementMode = "saeobdan".equals(dataSource) ? "2" : "1";

        // employeeCode → 본사DATA=수금사원, 사업단DATA=모집사원
        String recruitEmpCode = "saeobdan".equals(dataSource) ? employeeCode : null;
        String collectionEmpCode = "saeobdan".equals(dataSource) ? null : employeeCode;

        Pageable pageable = PageRequest.of(0, Integer.MAX_VALUE);

        ResponseContractMasterPage resp = contractService.searchContractsResponse(
                resolvedInsurerCode,    // insuranceCompanyCode
                null,                   // policyNumber
                contractDateFrom,       // contractDateFrom
                contractDateTo,         // contractDateTo
                contractStatus,         // contractStatus
                null,                   // contractorName
                null,                   // insuredName
                recruitEmpCode,         // recruitEmployeeCode
                collectionEmpCode,      // collectionEmployeeCode
                productType,            // contractType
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

    /**
     * 조직 소속 사원 목록 (재적인원 계산용)
     * SY_마감_사원마스터 캐시에서 조직 하위 재직 사원의 코드+조직명을 반환.
     * 프론트에서 계약 데이터와 크로스체크하여 가동인원/가동율 계산.
     */
    @GetMapping("/org-employees")
    public List<Map<String, String>> getOrgEmployees(
            @RequestParam(required = false) String storeCode) {

        Set<String> empCodes;
        if (storeCode != null && !storeCode.isEmpty()) {
            empCodes = closingDataCacheService.getOrgEmployeeCodes(storeCode, false);
        } else {
            // storeCode 없으면 전체 재직 사원
            empCodes = new HashSet<>();
            for (Map.Entry<String, SyClosingEmployeeMaster> entry : closingDataCacheService.getEmployeeMap().entrySet()) {
                if (closingDataCacheService.isActive(entry.getKey())) {
                    empCodes.add(entry.getKey());
                }
            }
        }

        List<Map<String, String>> result = new ArrayList<>(empCodes.size());
        for (String code : empCodes) {
            SyClosingEmployeeMaster e = closingDataCacheService.getEmployee(code);
            if (e == null) continue;
            Map<String, String> m = new LinkedHashMap<>(7);
            m.put("employeeCode", code);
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
