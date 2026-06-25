package com.appdoggaebi.megaliferootback.stats.controller;

import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMasterPage;
import com.appdoggaebi.megaliferootback.stats.controller.dto.StatsPerformanceSummaryRowMapper;
import com.appdoggaebi.megaliferootback.stats.controller.dto.StatsPerformanceSummaryRowResponse;
import com.appdoggaebi.megaliferootback.stats.controller.docs.StatsApi;
import com.appdoggaebi.megaliferootback.stats.service.StatsService;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/stats")
@Slf4j
public class StatsController implements StatsApi {

    private final StatsService statsService;
    private final ClosingDataCacheService closingDataCacheService;

    // ── 0: 영업일보(인별,조직) → 0_closing-hq/0_DailyReport, 1_closing-bu/0_DailyReport ──

    // 영업일보 계약 조회 → 4_stats/0_closing-hq/0_DailyReport, 1_closing-bu/0_DailyReport
    @Override
    @GetMapping("/daily-report/contracts")
    public List<Dto0_ContractMaster> getDailyReportContracts(@RequestParam(required = false) String storeCode, @RequestParam(required = false) String contractDateFrom, @RequestParam(required = false) String contractDateTo, @RequestParam(required = false) String contractType, @RequestParam(required = false) String insurerType, @RequestParam(required = false) String insurerCode, @RequestParam(required = false) String paymentMethod, @RequestParam(required = false) String employeeCode, @RequestParam(required = false) String dataSource) {

        String resolvedInsurerCode = insurerCode;
        if ((resolvedInsurerCode == null || resolvedInsurerCode.isEmpty()) && insurerType != null) {
            if ("생보".equals(insurerType)) resolvedInsurerCode = "ISR1";
            else if ("손보".equals(insurerType)) resolvedInsurerCode = "ISR2";
        }

        boolean isSaeobdan = "saeobdan".equals(dataSource);

        if (isSaeobdan) {
            ResponseContractMasterPage gaResp = statsService.searchGaContracts(resolvedInsurerCode, null, contractDateFrom, contractDateTo, null, null, null, null, employeeCode, contractType, null, null, paymentMethod, storeCode, "1");
            return gaResp.getContent() != null ? gaResp.getContent() : Collections.emptyList();
        } else {
            String managementMode = "1";
            String collectionEmpCode = employeeCode;
            ResponseContractMasterPage resp = statsService.searchContractsResponse(resolvedInsurerCode, null, contractDateFrom, contractDateTo, "C01", null, null, null, collectionEmpCode, contractType, null, null, storeCode, null, null, paymentMethod, null, null, managementMode, null, false);
            return resp.getContent() != null ? resp.getContent() : Collections.emptyList();
        }
    }

    // ── 1: 보험사별 실적순위 → 0_closing-hq/1_InsuranceRank, 1_closing-bu/1_InsuranceRank ──

    // 보험사별 실적순위 → 4_stats/0_closing-hq/1_InsuranceRank, 1_closing-bu/1_InsuranceRank
    @Override
    @GetMapping("/insurance-ranking/contracts")
    public List<Dto0_ContractMaster> getInsuranceRankingContracts(@RequestParam(required = false) String storeCode, @RequestParam(required = false) String performanceMonth, @RequestParam(required = false) String dataSource) {

        if (performanceMonth == null || performanceMonth.length() < 6) return Collections.emptyList();

        int year = Integer.parseInt(performanceMonth.substring(0, 4));
        int month = Integer.parseInt(performanceMonth.substring(4, 6));

        int prevYear = month == 1 ? year - 1 : year;
        int prevMonth = month == 1 ? 12 : month - 1;
        String prevFrom = String.format("%04d%02d01", prevYear, prevMonth);

        java.time.LocalDate today = java.time.LocalDate.now();
        String todayStr = today.format(java.time.format.DateTimeFormatter.ofPattern("yyyyMMdd"));
        String currentYM = todayStr.substring(0, 6);

        String currentTo;
        if (performanceMonth.equals(currentYM)) {
            currentTo = todayStr;
        } else {
            java.time.YearMonth curYm = java.time.YearMonth.of(year, month);
            currentTo = performanceMonth + String.format("%02d", curYm.lengthOfMonth());
        }

        boolean isSaeobdan = "saeobdan".equals(dataSource);
        Set<String> allowedCycles = Set.of("월납", "6월납", "연납", "년납");

        if (isSaeobdan) {
            ResponseContractMasterPage gaResp = statsService.searchGaContracts(null, null, prevFrom, currentTo, null, null, null, null, null, null, null, null, null, storeCode, "1");
            List<Dto0_ContractMaster> gaResults = gaResp.getContent() != null ? gaResp.getContent() : Collections.emptyList();
            return gaResults.stream().filter(c -> c.getPaymentCycle() != null && allowedCycles.contains(c.getPaymentCycle())).collect(Collectors.toList());
        } else {
            ResponseContractMasterPage resp = statsService.searchContractsResponse(null, null, prevFrom, currentTo, null, null, null, null, null, null, null, null, storeCode, null, null, null, null, null, "1", null, false);
            List<Dto0_ContractMaster> all = resp.getContent() != null ? resp.getContent() : Collections.emptyList();
            return all.stream().filter(c -> c.getPaymentCycle() != null && allowedCycles.contains(c.getPaymentCycle())).collect(Collectors.toList());
        }
    }

    // ── 2: 업적총괄 → 0_closing-hq/2_PerformanceSummary, 1_closing-bu/2_PerformanceSummary ──

    // 업적총괄 (서버 집계) → 4_stats/0_closing-hq/2_PerformanceSummary, 1_closing-bu/2_PerformanceSummary
    @Override
    @GetMapping("/performance-summary")
    public List<StatsPerformanceSummaryRowResponse> getPerformanceSummary(@RequestParam(required = false) String storeCode, @RequestParam(required = false) String contractDateFrom, @RequestParam(required = false) String contractDateTo, @RequestParam(required = false) String insurerCode, @RequestParam(required = false) String insurerType, @RequestParam(required = false) String orgLevel, @RequestParam(required = false) String contractStatus, @RequestParam(required = false) String employmentType, @RequestParam(required = false) String productType, @RequestParam(required = false) String paymentMethod, @RequestParam(required = false) String employeeCode, @RequestParam(required = false) String employeeName, @RequestParam(required = false) String includeSubOrg, @RequestParam(required = false) String dataSource) {

        String resolvedInsurerCode = insurerCode;
        if ((resolvedInsurerCode == null || resolvedInsurerCode.isEmpty()) && insurerType != null) {
            if ("생보".equals(insurerType)) resolvedInsurerCode = "ISR1";
            else if ("손보".equals(insurerType)) resolvedInsurerCode = "ISR2";
        }
        boolean isBonsa = !"saeobdan".equals(dataSource);

        List<Dto0_ContractMaster> contracts;
        if (isBonsa) {
            ResponseContractMasterPage resp = statsService.searchContractsResponse(resolvedInsurerCode, null, contractDateFrom, contractDateTo, contractStatus, null, null, null, employeeCode, productType, null, null, storeCode, null, null, paymentMethod, null, null, "1", null, false);
            contracts = resp.getContent() != null ? resp.getContent() : Collections.emptyList();
        } else {
            ResponseContractMasterPage gaResp = statsService.searchGaContracts(resolvedInsurerCode, null, contractDateFrom, contractDateTo, contractStatus, null, null, null, employeeCode, productType, null, null, paymentMethod, storeCode, "1");
            contracts = gaResp.getContent() != null ? gaResp.getContent() : Collections.emptyList();
        }

        String resolvedStore = (storeCode != null && !storeCode.isEmpty()) ? storeCode : "0000000010";
        String dateToClean = contractDateTo != null ? contractDateTo.replace("-", "") : null;
        String monthTo = (dateToClean != null && dateToClean.length() >= 6) ? dateToClean.substring(0, 6) : null;

        List<SyClosingEmployeeMaster> orgEmployees;
        String empTypeFilter = "영업사원";
        if (monthTo != null) {
            orgEmployees = closingDataCacheService.getOrgEmployeesForMonth(resolvedStore, monthTo, empTypeFilter);
            orgEmployees = orgEmployees.stream().filter(e -> !"후보자".equals(e.getEmploymentTypeName())).collect(Collectors.toList());
        } else {
            Set<String> empCodes = closingDataCacheService.getOrgEmployeeCodes(resolvedStore, false);
            orgEmployees = new ArrayList<>();
            for (String code : empCodes) {
                SyClosingEmployeeMaster e = closingDataCacheService.getEmployee(code);
                if (e != null) orgEmployees.add(e);
            }
        }

        String level = (orgLevel != null && !orgLevel.isEmpty()) ? orgLevel : "사업단";
        return aggregatePerformanceSummary(contracts, orgEmployees, level, isBonsa).stream()
                .map(StatsPerformanceSummaryRowMapper::fromLegacyRow)
                .toList();
    }

    // ── 3: 보험사별현황 → 0_closing-hq/3_InsuranceStatus, 1_closing-bu/3_InsuranceStatus ──

    // 보험사별현황 계약 조회 → 4_stats/0_closing-hq/3_InsuranceStatus, 1_closing-bu/3_InsuranceStatus
    @Override
    @GetMapping("/insurance-status/contracts")
    public List<Dto0_ContractMaster> getInsuranceStatusContracts(@RequestParam(required = false) String storeCode, @RequestParam(required = false) String contractDateFrom, @RequestParam(required = false) String contractDateTo, @RequestParam(required = false) String insurerCode, @RequestParam(required = false) String insurerType, @RequestParam(required = false) String contractStatus, @RequestParam(required = false) String paymentMethod, @RequestParam(required = false) String productType, @RequestParam(required = false) String employeeCode, @RequestParam(required = false) String employmentType, @RequestParam(required = false) String dataSource) {

        String resolvedInsurerCode = insurerCode;
        if ((resolvedInsurerCode == null || resolvedInsurerCode.isEmpty()) && insurerType != null) {
            if ("생보".equals(insurerType)) resolvedInsurerCode = "ISR1";
            else if ("손보".equals(insurerType)) resolvedInsurerCode = "ISR2";
        }

        boolean isSaeobdan = "saeobdan".equals(dataSource);
        List<Dto0_ContractMaster> result;

        if (isSaeobdan) {
            ResponseContractMasterPage gaResp = statsService.searchGaContracts(resolvedInsurerCode, null, contractDateFrom, contractDateTo, contractStatus, null, null, null, employeeCode, productType, null, null, paymentMethod, storeCode, "1");
            result = gaResp.getContent() != null ? gaResp.getContent() : Collections.emptyList();
        } else {
            ResponseContractMasterPage resp = statsService.searchContractsResponse(resolvedInsurerCode, null, contractDateFrom, contractDateTo, contractStatus, null, null, null, employeeCode, productType, null, null, storeCode, null, null, paymentMethod, null, null, "1", null, false);
            result = resp.getContent() != null ? resp.getContent() : Collections.emptyList();
        }

        result = result.stream().filter(dto -> {
            String ds = dto.getContractDetailStatus();
            String is = dto.getContractStatusInsurer();
            if (("01".equals(ds) || "06".equals(ds)) && is != null && is.isEmpty()) return false;
            return true;
        }).collect(Collectors.toList());

        if (employmentType != null && !employmentType.isEmpty()) {
            result = result.stream().filter(dto -> {
                String empCode = dto.getCollectionEmployeeCode();
                if (empCode == null || empCode.isEmpty()) return false;
                SyClosingEmployeeMaster emp = closingDataCacheService.getEmployee(empCode);
                if (emp == null) return false;
                return employmentType.equals(emp.getEmploymentTypeName());
            }).collect(Collectors.toList());
        }

        return result;
    }

    // ── 4: 월별업적현황 → 0_closing-hq/4_MonthlyPerformance, 1_closing-bu/4_MonthlyPerformance ──

    // 월별업적현황 계약 조회 → 4_stats/0_closing-hq/4_MonthlyPerformance, 1_closing-bu/4_MonthlyPerformance
    @Override
    @GetMapping("/monthly-performance/contracts")
    public List<Dto0_ContractMaster> getMonthlyPerformanceContracts(@RequestParam(required = false) String storeCode, @RequestParam(required = false) String contractDateFrom, @RequestParam(required = false) String contractDateTo, @RequestParam(required = false) String insurerCode, @RequestParam(required = false) String insurerType, @RequestParam(required = false) String contractStatus, @RequestParam(required = false) String paymentMethod, @RequestParam(required = false) String productType, @RequestParam(required = false) String employeeCode, @RequestParam(required = false) String employmentType, @RequestParam(required = false) String dataSource) {

        String resolvedInsurerCode = insurerCode;
        if ((resolvedInsurerCode == null || resolvedInsurerCode.isEmpty()) && insurerType != null) {
            if ("생보".equals(insurerType)) resolvedInsurerCode = "ISR1";
            else if ("손보".equals(insurerType)) resolvedInsurerCode = "ISR2";
        }

        boolean isSaeobdan = "saeobdan".equals(dataSource);
        List<Dto0_ContractMaster> result;

        if (isSaeobdan) {
            ResponseContractMasterPage gaResp = statsService.searchGaContracts(resolvedInsurerCode, null, contractDateFrom, contractDateTo, contractStatus, null, null, null, employeeCode, productType, null, null, paymentMethod, storeCode, "1");
            result = gaResp.getContent() != null ? gaResp.getContent() : Collections.emptyList();
        } else {
            ResponseContractMasterPage resp = statsService.searchContractsResponse(resolvedInsurerCode, null, contractDateFrom, contractDateTo, contractStatus, null, null, null, employeeCode, productType, null, null, storeCode, null, null, paymentMethod, null, null, "1", null, false);
            result = resp.getContent() != null ? resp.getContent() : Collections.emptyList();
        }

        if (isSaeobdan && productType != null && !productType.isEmpty()) {
            final String pt = productType;
            result = result.stream().filter(dto -> pt.equals(dto.getContractType())).collect(Collectors.toList());
        }

        if (employmentType != null && !employmentType.isEmpty()) {
            result = result.stream().filter(dto -> {
                String empCode = dto.getCollectionEmployeeCode();
                if (empCode == null || empCode.isEmpty()) return false;
                SyClosingEmployeeMaster emp = closingDataCacheService.getEmployee(empCode);
                if (emp == null) return false;
                return employmentType.equals(emp.getEmploymentTypeName());
            }).collect(Collectors.toList());
        }

        return result;
    }

    // ── 5: 부서별업적순위 → 0_closing-hq/5_DeptRank, 1_closing-bu/5_DeptRank ──

    // 부서별업적순위 계약 조회 → 4_stats/0_closing-hq/5_DeptRank, 1_closing-bu/5_DeptRank
    @Override
    @GetMapping("/dept-ranking/contracts")
    public List<Dto0_ContractMaster> getDeptRankingContracts(@RequestParam(required = false) String storeCode, @RequestParam(required = false) String contractDateFrom, @RequestParam(required = false) String contractDateTo, @RequestParam(required = false) String insurerCode, @RequestParam(required = false) String insurerType, @RequestParam(required = false) String contractStatus, @RequestParam(required = false) String paymentMethod, @RequestParam(required = false) String productType, @RequestParam(required = false) String dataSource) {

        String resolvedInsurerCode = insurerCode;
        if ((resolvedInsurerCode == null || resolvedInsurerCode.isEmpty()) && insurerType != null) {
            if ("생보".equals(insurerType)) resolvedInsurerCode = "ISR1";
            else if ("손보".equals(insurerType)) resolvedInsurerCode = "ISR2";
        }

        boolean isSaeobdan = "saeobdan".equals(dataSource);

        if (isSaeobdan) {
            ResponseContractMasterPage gaResp = statsService.searchGaContracts(resolvedInsurerCode, null, contractDateFrom, contractDateTo, contractStatus, null, null, null, null, productType, null, null, paymentMethod, storeCode, "1");
            return gaResp.getContent() != null ? gaResp.getContent() : Collections.emptyList();
        }

        ResponseContractMasterPage resp = statsService.searchContractsResponse(resolvedInsurerCode, null, contractDateFrom, contractDateTo, contractStatus, null, null, null, null, productType, null, null, storeCode, null, null, paymentMethod, null, null, "1", null, false);
        return resp.getContent() != null ? resp.getContent() : Collections.emptyList();
    }

    // ══════════════════════════════════════════════════════
    // 업적총괄 서버 집계 (private helper methods)
    // ══════════════════════════════════════════════════════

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
            default: return 0;
        }
        return Math.round((double) premium / divisor);
    }

    private static final int L_CNT = 0, L_MO = 1, L_FI = 2, L_MI = 3;
    private static final int N_CNT = 4, N_MO = 5, N_FI = 6, N_MI = 7;
    private static final int A_CNT = 8, A_PRM = 9, G_CNT = 10, G_PRM = 11;
    private static final int LPT_WHOLE = 12, LPT_PROTECT = 13, LPT_CI = 14, LPT_EXEC = 15, LPT_TERM = 16;
    private static final int LPT_ANNUITY = 17, LPT_ANN_SAV = 18, LPT_VAR_WHOLE = 19, LPT_VUL = 20, LPT_VA = 21;
    private static final int NPT_PROTECT = 22, NPT_ANNUITY = 23, NPT_PROPERTY = 24, NPT_SAVINGS = 25;
    private static final int METRICS_LEN = 26;

    private void addContractMetrics(long[] m, Dto0_ContractMaster c) {
        String isr = c.getInsuranceCompanyCode() != null ? c.getInsuranceCompanyCode() : "";
        String ct = c.getContractType() != null ? c.getContractType() : "";
        long premium = c.getFirstPremium() != null ? c.getFirstPremium() : 0;
        long monthlyP = calcMonthlyPremium(c);
        long monthlyIns = c.getMonthlyPremium() != null ? c.getMonthlyPremium() : 0;
        String pg = c.getProductGroup() != null ? c.getProductGroup().trim() : "";

        if ("자동차".equals(ct)) { m[A_CNT]++; m[A_PRM] += premium; }
        else if ("일반".equals(ct)) { m[G_CNT]++; m[G_PRM] += premium; }
        else if (isr.startsWith("ISR1")) {
            m[L_CNT]++; m[L_FI] += premium; m[L_MO] += monthlyP; m[L_MI] += monthlyIns;
            switch (pg) { case "종신": m[LPT_WHOLE]+=premium; break; case "보장": m[LPT_PROTECT]+=premium; break; case "CI": m[LPT_CI]+=premium; break; case "경영인정기": m[LPT_EXEC]+=premium; break; case "정기": m[LPT_TERM]+=premium; break; case "연금": m[LPT_ANNUITY]+=premium; break; case "연금저축": m[LPT_ANN_SAV]+=premium; break; case "변액종신": m[LPT_VAR_WHOLE]+=premium; break; case "VUL": m[LPT_VUL]+=premium; break; case "VA": m[LPT_VA]+=premium; break; }
        } else if (isr.startsWith("ISR2")) {
            m[N_CNT]++; m[N_FI] += premium; m[N_MO] += monthlyP; m[N_MI] += monthlyIns;
            switch (pg) { case "보장": m[NPT_PROTECT]+=premium; break; case "연금": m[NPT_ANNUITY]+=premium; break; case "재물": m[NPT_PROPERTY]+=premium; break; case "저축": m[NPT_SAVINGS]+=premium; break; }
        }
    }

    private void addArrays(long[] target, long[] source) { for (int i = 0; i < target.length; i++) target[i] += source[i]; }

    private void putMetrics(Map<String, Object> row, long[] m) {
        row.put("lifeCount", m[L_CNT]); row.put("lifeMonthlyPremium", m[L_MO]); row.put("lifeFirstPremium", m[L_FI]); row.put("lifeMonthlyInsurance", m[L_MI]);
        row.put("lifeWholeLife", m[LPT_WHOLE]); row.put("lifeProtection", m[LPT_PROTECT]); row.put("lifeCi", m[LPT_CI]); row.put("lifeExecutive", m[LPT_EXEC]); row.put("lifeTerm", m[LPT_TERM]);
        row.put("lifeAnnuity", m[LPT_ANNUITY]); row.put("lifeAnnuitySavings", m[LPT_ANN_SAV]); row.put("lifeVariableWholeLife", m[LPT_VAR_WHOLE]); row.put("lifeVul", m[LPT_VUL]); row.put("lifeVa", m[LPT_VA]);
        row.put("nonLifeCount", m[N_CNT]); row.put("nonLifeMonthlyPremium", m[N_MO]); row.put("nonLifeFirstPremium", m[N_FI]); row.put("nonLifeMonthlyInsurance", m[N_MI]);
        row.put("nonLifeProtection", m[NPT_PROTECT]); row.put("nonLifeAnnuity", m[NPT_ANNUITY]); row.put("nonLifeProperty", m[NPT_PROPERTY]); row.put("nonLifeSavings", m[NPT_SAVINGS]);
        row.put("autoCount", m[A_CNT]); row.put("autoPremium", m[A_PRM]); row.put("generalCount", m[G_CNT]); row.put("generalPremium", m[G_PRM]);
    }

    private void putInsurerBreakdown(Map<String, Object> row, Map<String, Long> breakdown) {
        if (breakdown == null || breakdown.isEmpty()) return;
        for (Map.Entry<String, Long> e : breakdown.entrySet()) row.put(e.getKey(), e.getValue());
    }

    private void addInsurerBreakdown(Map<String, Long> map, Dto0_ContractMaster c) {
        String insurerName = c.getInsuranceCompanyName(); if (insurerName == null || insurerName.isEmpty()) return;
        String isr = c.getInsuranceCompanyCode() != null ? c.getInsuranceCompanyCode() : "";
        String pg = c.getProductGroup() != null ? c.getProductGroup().trim() : "";
        long premium = c.getFirstPremium() != null ? c.getFirstPremium() : 0; if (premium == 0) return;
        String suffix;
        if (isr.startsWith("ISR1")) { switch (pg) { case "종신": suffix="종신보험료"; break; case "보장": suffix="보장보험료"; break; case "CI": suffix="CI보험료"; break; case "경영인정기": suffix="경영인정기보험료"; break; case "정기": suffix="정기보험료"; break; case "연금": suffix="연금보험료"; break; case "연금저축": suffix="연금저축보험료"; break; case "변액종신": suffix="변액종신보험료"; break; case "VUL": suffix="VUL보험료"; break; case "VA": suffix="VA보험료"; break; default: return; } }
        else if (isr.startsWith("ISR2")) { switch (pg) { case "연금": suffix="연금보험료"; break; case "저축": suffix="저축보험료"; break; case "보장": suffix="보장보험료"; break; case "재물": suffix="재물보험료"; break; default: return; } }
        else return;
        map.merge(insurerName + "_" + suffix, premium, Long::sum);
    }

    private String empOrgKey(SyClosingEmployeeMaster e, String orgLevel) {
        String bu = safe(e.getBusinessUnitName()); String hq = safe(e.getHeadquartersName()); String br = safe(e.getSubBranchName()); String ct = safe(e.getName()); String tm = safe(e.getTeamName());
        if (bu.isEmpty()) { String ds = e.getDirectStoreCode(); if (ds != null && !ds.isEmpty()) { String sn = closingDataCacheService.getStoreName(ds); if (sn != null && !sn.isEmpty()) bu = sn; } }
        switch (orgLevel) {
            case "사업단": return bu.isEmpty() ? "(미분류)" : bu;
            case "본부": return (bu.isEmpty() ? "(미분류)" : bu) + "|" + (hq.isEmpty() ? bu : hq);
            case "지점": return (bu.isEmpty() ? "(미분류)" : bu) + "|" + hq + "|" + (br.isEmpty() ? hq : br);
            case "센터": return bu + "|" + hq + "|" + br + "|" + (ct.isEmpty() ? br : ct);
            case "팀": return bu + "|" + hq + "|" + br + "|" + ct + "|" + (tm.isEmpty() ? ct : tm);
            default: return bu.isEmpty() ? "(미분류)" : bu;
        }
    }

    private static class OrgGroup {
        final Set<String> total = new HashSet<>(); final Set<String> active = new HashSet<>();
        final long[] metrics = new long[METRICS_LEN]; final Map<String, Long> insurerBreakdown = new LinkedHashMap<>();
    }

    private List<Map<String, Object>> aggregatePerformanceSummary(List<Dto0_ContractMaster> contracts, List<SyClosingEmployeeMaster> orgEmployees, String orgLevel, boolean isBonsa) {
        Map<String, long[]> contractEmpMap = new HashMap<>(); Map<String, Map<String, Long>> empInsurerMap = new HashMap<>();
        for (Dto0_ContractMaster c : contracts) { String empCode = c.getCollectionEmployeeCode(); if (empCode == null || empCode.isEmpty()) continue; long[] m = contractEmpMap.computeIfAbsent(empCode, k -> new long[METRICS_LEN]); addContractMetrics(m, c); if (!isBonsa) addInsurerBreakdown(empInsurerMap.computeIfAbsent(empCode, k -> new LinkedHashMap<>()), c); }
        Set<String> orgEmpSet = new HashSet<>(); for (SyClosingEmployeeMaster emp : orgEmployees) orgEmpSet.add(emp.getEmployeeCode());

        if ("FC".equals(orgLevel)) {
            List<Map<String, Object>> rows = new ArrayList<>();
            for (SyClosingEmployeeMaster emp : orgEmployees) { long[] m = contractEmpMap.getOrDefault(emp.getEmployeeCode(), new long[METRICS_LEN]); boolean isActive = contractEmpMap.containsKey(emp.getEmployeeCode()); Map<String, Object> row = new LinkedHashMap<>(); row.put("buName", safe(emp.getBusinessUnitName())); row.put("hqName", safe(emp.getHeadquartersName())); row.put("brName", safe(emp.getSubBranchName())); row.put("ctName", safe(emp.getName())); row.put("tmName", safe(emp.getTeamName())); row.put("storeName", emp.getEmployeeName()); row.put("employeeCode", emp.getEmployeeCode()); row.put("employeeName", emp.getEmployeeName()); row.put("headCountTotal", 1); row.put("headCountActive", isActive ? 1 : 0); row.put("activeRate", isActive ? "100.0" : "0.0"); putMetrics(row, m); putInsurerBreakdown(row, empInsurerMap.get(emp.getEmployeeCode())); rows.add(row); }
            for (Map.Entry<String, long[]> entry : contractEmpMap.entrySet()) { if (!orgEmpSet.contains(entry.getKey())) { SyClosingEmployeeMaster ce = closingDataCacheService.getEmployee(entry.getKey()); Map<String, Object> row = new LinkedHashMap<>(); row.put("buName", ce != null ? safe(ce.getBusinessUnitName()) : "(미분류)"); row.put("hqName", ce != null ? safe(ce.getHeadquartersName()) : ""); row.put("brName", ce != null ? safe(ce.getSubBranchName()) : ""); row.put("ctName", ce != null ? safe(ce.getName()) : ""); row.put("tmName", ce != null ? safe(ce.getTeamName()) : ""); row.put("storeName", ce != null ? ce.getEmployeeName() : entry.getKey()); row.put("employeeCode", entry.getKey()); row.put("employeeName", ce != null ? ce.getEmployeeName() : entry.getKey()); row.put("headCountTotal", 0); row.put("headCountActive", 1); row.put("activeRate", "0.0"); putMetrics(row, entry.getValue()); putInsurerBreakdown(row, empInsurerMap.get(entry.getKey())); rows.add(row); } }
            rows.sort(Comparator.comparing((Map<String, Object> r) -> str(r, "buName")).thenComparing(r -> str(r, "hqName")).thenComparing(r -> str(r, "employeeName")));
            return rows;
        }

        Map<String, OrgGroup> orgGrouped = new LinkedHashMap<>();
        for (SyClosingEmployeeMaster emp : orgEmployees) { String key = empOrgKey(emp, orgLevel); OrgGroup g = orgGrouped.computeIfAbsent(key, k -> new OrgGroup()); g.total.add(emp.getEmployeeCode()); long[] em = contractEmpMap.get(emp.getEmployeeCode()); if (em != null) { g.active.add(emp.getEmployeeCode()); addArrays(g.metrics, em); } Map<String, Long> ei = empInsurerMap.get(emp.getEmployeeCode()); if (ei != null) for (Map.Entry<String, Long> ie : ei.entrySet()) g.insurerBreakdown.merge(ie.getKey(), ie.getValue(), Long::sum); }
        for (Map.Entry<String, long[]> entry : contractEmpMap.entrySet()) { if (!orgEmpSet.contains(entry.getKey())) { SyClosingEmployeeMaster ce = closingDataCacheService.getEmployee(entry.getKey()); String key = ce != null ? empOrgKey(ce, orgLevel) : "(미분류)"; OrgGroup g = orgGrouped.computeIfAbsent(key, k -> new OrgGroup()); addArrays(g.metrics, entry.getValue()); Map<String, Long> ei = empInsurerMap.get(entry.getKey()); if (ei != null) for (Map.Entry<String, Long> ie : ei.entrySet()) g.insurerBreakdown.merge(ie.getKey(), ie.getValue(), Long::sum); } }

        List<Map<String, Object>> rows = new ArrayList<>();
        for (Map.Entry<String, OrgGroup> entry : orgGrouped.entrySet()) { String key = entry.getKey(); OrgGroup g = entry.getValue(); String[] parts = key.split("\\|", -1); int total = g.total.size(); int active = g.active.size(); Map<String, Object> row = new LinkedHashMap<>(); row.put("buName", parts.length > 0 ? parts[0] : ""); row.put("hqName", parts.length > 1 ? parts[1] : ""); row.put("brName", parts.length > 2 ? parts[2] : ""); row.put("ctName", parts.length > 3 ? parts[3] : ""); row.put("tmName", parts.length > 4 ? parts[4] : ""); row.put("storeName", parts[parts.length - 1]); row.put("headCountTotal", total); row.put("headCountActive", active); row.put("activeRate", total > 0 ? String.format("%.1f", (double) active / total * 100) : "0.0"); putMetrics(row, g.metrics); putInsurerBreakdown(row, g.insurerBreakdown); rows.add(row); }
        rows.sort((a, b) -> { int c = naturalCompare(str(a, "buName"), str(b, "buName")); if (c != 0) return c; c = naturalCompare(str(a, "hqName"), str(b, "hqName")); if (c != 0) return c; return naturalCompare(str(a, "storeName"), str(b, "storeName")); });
        return rows;
    }

    private String str(Map<String, Object> m, String key) { Object v = m.get(key); return v != null ? v.toString() : ""; }
    private String safe(String v) { return v != null ? v.trim() : ""; }

    private int naturalCompare(String a, String b) {
        if (a == null) a = ""; if (b == null) b = "";
        int i = 0, j = 0;
        while (i < a.length() && j < b.length()) { char ca = a.charAt(i), cb = b.charAt(j); if (Character.isDigit(ca) && Character.isDigit(cb)) { long numA = 0, numB = 0; while (i < a.length() && Character.isDigit(a.charAt(i))) { numA = numA * 10 + (a.charAt(i) - '0'); i++; } while (j < b.length() && Character.isDigit(b.charAt(j))) { numB = numB * 10 + (b.charAt(j) - '0'); j++; } if (numA != numB) return Long.compare(numA, numB); } else { if (ca != cb) return Character.compare(ca, cb); i++; j++; } }
        return Integer.compare(a.length(), b.length());
    }
}
