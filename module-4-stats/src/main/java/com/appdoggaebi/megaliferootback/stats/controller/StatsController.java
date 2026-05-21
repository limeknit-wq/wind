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

import java.util.*;
import java.util.stream.Collectors;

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
     * 보험사별 현황 - Insurance company status (legacy)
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
     * 보험사별 현황 - ContractService 위임, 집계는 프론트에서 처리
     * bonsa(본사DATA) → managementMode='1'(수금사원), saeobdan(사업단DATA) → managementMode='2'(모집사원)
     */
    @GetMapping("/insurance-status/contracts")
    public List<Dto0_ContractMaster> getInsuranceStatusContracts(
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
                contractStatus,         // contractStatus (프론트에서 전달)
                null,                   // contractorName
                null,                   // insuredName
                recruitEmpCode,         // recruitEmployeeCode
                collectionEmpCode,      // collectionEmployeeCode
                productType,            // contractType (장기/일반/자동차)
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
     * 부서별 업적순위 - ContractService 위임, 집계는 프론트에서 처리
     * 프론트에서 queryType/rankingType에 따라 그룹핑+정렬 처리
     */
    @GetMapping("/dept-ranking/contracts")
    public List<Dto0_ContractMaster> getDeptRankingContracts(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String productType,
            @RequestParam(required = false) String dataSource) {

        String managementMode = "1";

        // insurerType → insurerCode prefix 변환 (생보=ISR1, 손보=ISR2)
        String resolvedInsurerCode = insurerCode;
        if ((resolvedInsurerCode == null || resolvedInsurerCode.isEmpty()) && insurerType != null) {
            if ("생보".equals(insurerType)) resolvedInsurerCode = "ISR1";
            else if ("손보".equals(insurerType)) resolvedInsurerCode = "ISR2";
        }

        Pageable pageable = PageRequest.of(0, Integer.MAX_VALUE);

        ResponseContractMasterPage resp = contractService.searchContractsResponse(
                resolvedInsurerCode,    // insuranceCompanyCode
                null,                   // policyNumber
                contractDateFrom,       // contractDateFrom
                contractDateTo,         // contractDateTo
                contractStatus,         // contractStatus
                null,                   // contractorName
                null,                   // insuredName
                null,                   // recruitEmployeeCode
                null,                   // collectionEmployeeCode
                productType,            // contractType (장기/일반/자동차)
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

        List<Dto0_ContractMaster> contracts = resp.getContent() != null ? resp.getContent() : Collections.emptyList();

        // 영업사원만 포함 (업적총괄과 동일 — MegaNet: 사원구분='영업사원' + 집계대상='Y')
        String resolvedStore = (storeCode != null && !storeCode.isEmpty()) ? storeCode : "0000000010";
        String dateToClean = contractDateTo != null ? contractDateTo.replace("-", "") : null;
        String monthTo = (dateToClean != null && dateToClean.length() >= 6) ? dateToClean.substring(0, 6) : null;
        Set<String> salesEmpCodes;
        if (monthTo != null) {
            List<SyClosingEmployeeMaster> salesEmps = closingDataCacheService.getOrgEmployeesForMonth(resolvedStore, monthTo, "영업사원");
            salesEmpCodes = salesEmps.stream().map(SyClosingEmployeeMaster::getEmployeeCode).collect(Collectors.toSet());
        } else {
            salesEmpCodes = closingDataCacheService.getOrgEmployeeCodes(resolvedStore, false);
        }
        contracts = contracts.stream()
                .filter(c -> {
                    String empCode = c.getCollectionEmployeeCode();
                    return empCode != null && salesEmpCodes.contains(empCode);
                })
                .collect(Collectors.toList());

        return contracts;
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

        // --- 1. 계약 조회 ---
        // MegaNet은 본사DATA/사업단DATA 모두 수금사원코드 기준으로 조회
        String resolvedInsurerCode = insurerCode;
        if ((resolvedInsurerCode == null || resolvedInsurerCode.isEmpty()) && insurerType != null) {
            if ("생보".equals(insurerType)) resolvedInsurerCode = "ISR1";
            else if ("손보".equals(insurerType)) resolvedInsurerCode = "ISR2";
        }
        boolean isBonsa = !"saeobdan".equals(dataSource);
        String managementMode = "1"; // 수금사원 기준 (MegaNet 동일)
        String collectionEmpCode = employeeCode; // 수금사원코드로 필터
        Pageable pageable = PageRequest.of(0, Integer.MAX_VALUE);
        ResponseContractMasterPage resp = contractService.searchContractsResponse(
                resolvedInsurerCode, null, contractDateFrom, contractDateTo,
                contractStatus, null, null, null, collectionEmpCode,
                productType, null, null, storeCode, null, null,
                paymentMethod, null, null, managementMode, null, false, pageable);

        List<Dto0_ContractMaster> contracts = resp.getContent() != null ? resp.getContent() : Collections.emptyList();

        // 사원명 필터 (수금사원 기준)
        if (employeeName != null && !employeeName.isEmpty()) {
            final String nameFilter = employeeName;
            contracts = contracts.stream().filter(c -> {
                String n = c.getCollectionEmployeeName();
                return n != null && n.contains(nameFilter);
            }).collect(Collectors.toList());
        }

        // --- 2. 재직 사원 조회 ---
        // MegaNet은 종료일자의 월도(LEFT(@종료일자,6))만 사용하여 재적인원 계산
        // F_재적기준(점포코드, LEFT(@종료일자,6)) + 사원구분='영업사원' + 집계대상='Y'
        String resolvedStore = (storeCode != null && !storeCode.isEmpty()) ? storeCode : "0000000010";
        String dateToClean = contractDateTo != null ? contractDateTo.replace("-", "") : null;
        String monthTo = (dateToClean != null && dateToClean.length() >= 6) ? dateToClean.substring(0, 6) : null;

        List<SyClosingEmployeeMaster> orgEmployees;
        String empTypeFilter = "영업사원";
        if (monthTo != null) {
            orgEmployees = closingDataCacheService.getOrgEmployeesForMonth(resolvedStore, monthTo, empTypeFilter);
        } else {
            Set<String> empCodes = closingDataCacheService.getOrgEmployeeCodes(resolvedStore, false);
            orgEmployees = new ArrayList<>();
            for (String code : empCodes) {
                SyClosingEmployeeMaster e = closingDataCacheService.getEmployee(code);
                if (e != null) orgEmployees.add(e);
            }
        }

        // --- 3. 집계 ---
        String level = (orgLevel != null && !orgLevel.isEmpty()) ? orgLevel : "사업단";
        return aggregatePerformanceSummary(contracts, orgEmployees, level, isBonsa);
    }

    // ── 업적총괄 서버 집계 ──

    /** 월납화보험료 계산 */
    private long calcMonthlyPremium(Dto0_ContractMaster c) {
        long premium = c.getOriginalPremium() != null ? c.getOriginalPremium() : 0;
        String cycle = c.getPaymentCycle() != null ? c.getPaymentCycle() : "";
        int divisor;
        switch (cycle) {
            case "월납": divisor = 1; break;
            case "2월납": divisor = 2; break;
            case "3월납": divisor = 3; break;
            case "6월납": divisor = 6; break;
            case "연납": case "년납": divisor = 12; break;
            default: return 0; // 일시납 등
        }
        return Math.round((double) premium / divisor);
    }

    // 메트릭 인덱스 상수
    private static final int L_CNT = 0, L_MO = 1, L_FI = 2, L_MI = 3;
    private static final int N_CNT = 4, N_MO = 5, N_FI = 6, N_MI = 7;
    private static final int A_CNT = 8, A_PRM = 9, G_CNT = 10, G_PRM = 11;

    /** 계약 1건 → 메트릭 배열에 누적 */
    private void addContractMetrics(long[] m, Dto0_ContractMaster c) {
        String isr = c.getInsuranceCompanyCode() != null ? c.getInsuranceCompanyCode() : "";
        String ct = c.getContractType() != null ? c.getContractType() : "";
        long premium = c.getFirstPremium() != null ? c.getFirstPremium() : 0;
        long monthlyP = calcMonthlyPremium(c);
        long monthlyIns = c.getMonthlyPremium() != null ? c.getMonthlyPremium() : 0;

        if ("자동차".equals(ct)) {
            m[A_CNT]++; m[A_PRM] += premium;
        } else if ("일반".equals(ct)) {
            m[G_CNT]++; m[G_PRM] += premium;
        } else if (isr.startsWith("ISR1")) {
            m[L_CNT]++; m[L_FI] += premium; m[L_MO] += monthlyP; m[L_MI] += monthlyIns;
        } else if (isr.startsWith("ISR2")) {
            m[N_CNT]++; m[N_FI] += premium; m[N_MO] += monthlyP; m[N_MI] += monthlyIns;
        }
    }

    /** 메트릭 배열 합산 */
    private void addArrays(long[] target, long[] source) {
        for (int i = 0; i < target.length; i++) target[i] += source[i];
    }

    /** Map에 메트릭 필드 삽입 */
    private void putMetrics(Map<String, Object> row, long[] m) {
        row.put("lifeCount", m[L_CNT]); row.put("lifeMonthlyPremium", m[L_MO]);
        row.put("lifeFirstPremium", m[L_FI]); row.put("lifeMonthlyInsurance", m[L_MI]);
        row.put("nonLifeCount", m[N_CNT]); row.put("nonLifeMonthlyPremium", m[N_MO]);
        row.put("nonLifeFirstPremium", m[N_FI]); row.put("nonLifeMonthlyInsurance", m[N_MI]);
        row.put("autoCount", m[A_CNT]); row.put("autoPremium", m[A_PRM]);
        row.put("generalCount", m[G_CNT]); row.put("generalPremium", m[G_PRM]);
    }

    /** 조직키 생성 — orgLevel에 따라 조직 계층 깊이 결정 */
    private String empOrgKey(SyClosingEmployeeMaster e, String orgLevel) {
        String bu = e.getBusinessUnitName() != null ? e.getBusinessUnitName() : "";
        String hq = e.getHeadquartersName() != null ? e.getHeadquartersName() : "";
        String br = e.getSubBranchName() != null ? e.getSubBranchName() : "";
        String ct = e.getName() != null ? e.getName() : "";        // 센터명
        String tm = e.getTeamName() != null ? e.getTeamName() : "";
        switch (orgLevel) {
            case "사업단": return bu.isEmpty() ? "(미분류)" : bu;
            case "본부": return bu + "|" + (hq.isEmpty() ? "(미분류)" : hq);
            case "지점": return bu + "|" + hq + "|" + (br.isEmpty() ? "(미분류)" : br);
            case "센터": return bu + "|" + hq + "|" + br + "|" + (ct.isEmpty() ? "(미분류)" : ct);
            case "팀": return bu + "|" + hq + "|" + br + "|" + ct + "|" + (tm.isEmpty() ? "(미분류)" : tm);
            default: return bu.isEmpty() ? "(미분류)" : bu;
        }
    }

    /** 조직그룹 — 재적/가동 Set + 메트릭 */
    private static class OrgGroup {
        final Set<String> total = new HashSet<>();
        final Set<String> active = new HashSet<>();
        final long[] metrics = new long[12];
    }

    /** 계약 + 사원 → 조직별 집계 행 */
    private List<Map<String, Object>> aggregatePerformanceSummary(
            List<Dto0_ContractMaster> contracts,
            List<SyClosingEmployeeMaster> orgEmployees,
            String orgLevel, boolean isBonsa) {

        // 1. 사원별 계약 메트릭 (수금사원코드 기준 — MegaNet 동일)
        Map<String, long[]> contractEmpMap = new HashMap<>();
        for (Dto0_ContractMaster c : contracts) {
            String empCode = c.getCollectionEmployeeCode();
            if (empCode == null || empCode.isEmpty()) continue;
            long[] m = contractEmpMap.computeIfAbsent(empCode, k -> new long[12]);
            addContractMetrics(m, c);
        }

        // FC 레벨: 사원별 1행
        if ("FC".equals(orgLevel)) {
            List<Map<String, Object>> rows = new ArrayList<>();
            for (SyClosingEmployeeMaster emp : orgEmployees) {
                long[] m = contractEmpMap.getOrDefault(emp.getEmployeeCode(), new long[12]);
                boolean isActive = contractEmpMap.containsKey(emp.getEmployeeCode());
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("buName", emp.getBusinessUnitName());
                row.put("hqName", emp.getHeadquartersName());
                row.put("brName", emp.getSubBranchName());
                row.put("ctName", emp.getName());
                row.put("tmName", emp.getTeamName());
                row.put("storeName", emp.getEmployeeName());
                row.put("employeeCode", emp.getEmployeeCode());
                row.put("employeeName", emp.getEmployeeName());
                row.put("headCountTotal", 1);
                row.put("headCountActive", isActive ? 1 : 0);
                row.put("activeRate", isActive ? "100.0" : "0.0");
                putMetrics(row, m);
                rows.add(row);
            }
            rows.sort(Comparator.comparing((Map<String, Object> r) -> str(r, "buName"))
                    .thenComparing(r -> str(r, "hqName"))
                    .thenComparing(r -> str(r, "employeeName")));
            return rows;
        }

        // 2. 조직 레벨 집계
        Map<String, OrgGroup> orgGrouped = new LinkedHashMap<>();

        // 재직 사원 → 재적인원
        for (SyClosingEmployeeMaster emp : orgEmployees) {
            String key = empOrgKey(emp, orgLevel);
            OrgGroup g = orgGrouped.computeIfAbsent(key, k -> new OrgGroup());
            g.total.add(emp.getEmployeeCode());
            long[] empMetrics = contractEmpMap.get(emp.getEmployeeCode());
            if (empMetrics != null) {
                g.active.add(emp.getEmployeeCode());
                addArrays(g.metrics, empMetrics);
            }
        }

        // orgEmployees(재적)에 없는 계약 사원 → 캐시에서 조직정보 조회 후 해당 조직에 배정
        // MegaNet은 계약 레코드의 현재 조직정보(수금_직상점포→F_ORG_TopDown)로 그룹핑하므로
        // 재적 스냅샷에 없는 사원도 현재 조직 기준으로 가동에 포함된다.
        Set<String> allOrgEmpCodes = new HashSet<>();
        for (OrgGroup g : orgGrouped.values()) {
            allOrgEmpCodes.addAll(g.total);
        }
        for (Map.Entry<String, long[]> entry : contractEmpMap.entrySet()) {
            if (!allOrgEmpCodes.contains(entry.getKey())) {
                SyClosingEmployeeMaster cachedEmp = closingDataCacheService.getEmployee(entry.getKey());
                String key;
                if (cachedEmp != null) {
                    key = empOrgKey(cachedEmp, orgLevel);
                } else {
                    key = "(미분류)";
                }
                OrgGroup g = orgGrouped.computeIfAbsent(key, k -> new OrgGroup());
                g.active.add(entry.getKey());
                addArrays(g.metrics, entry.getValue());
            }
        }

        // 3. 결과 행 생성
        List<Map<String, Object>> rows = new ArrayList<>();
        for (Map.Entry<String, OrgGroup> entry : orgGrouped.entrySet()) {
            String key = entry.getKey();
            OrgGroup g = entry.getValue();
            String[] parts = key.split("\\|", -1);
            int total = g.total.size();
            int active = g.active.size();

            Map<String, Object> row = new LinkedHashMap<>();
            row.put("buName", parts.length > 0 ? parts[0] : "");
            row.put("hqName", parts.length > 1 ? parts[1] : "");
            row.put("brName", parts.length > 2 ? parts[2] : "");
            row.put("ctName", parts.length > 3 ? parts[3] : "");
            row.put("tmName", parts.length > 4 ? parts[4] : "");
            row.put("storeName", parts[parts.length - 1]);
            row.put("headCountTotal", total);
            row.put("headCountActive", active);
            row.put("activeRate", total > 0 ? String.format("%.1f", (double) active / total * 100) : "0.0");
            putMetrics(row, g.metrics);
            rows.add(row);
        }

        rows.sort(Comparator.comparing((Map<String, Object> r) -> str(r, "buName"))
                .thenComparing(r -> str(r, "hqName"))
                .thenComparing(r -> str(r, "storeName")));
        return rows;
    }

    private String str(Map<String, Object> m, String key) {
        Object v = m.get(key);
        return v != null ? v.toString() : "";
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
