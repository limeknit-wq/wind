package com.appdoggaebi.megaliferootback.stats.service;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionDetailEmployee;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMasterPage;
import com.appdoggaebi.megaliferootback.contract.service.ContractService;
import com.appdoggaebi.megaliferootback.stats.domain.dto.*;
import com.appdoggaebi.megaliferootback.stats.repository.StatsQueryRepository;
import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeQdslRepository;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingStoreMaster;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;

import java.util.*;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class StatsService {

    private final StatsQueryRepository statsQueryRepository;
    private final EmployeeQdslRepository employeeRepository;
    private final ClosingDataCacheService closingDataCacheService;
    private final ContractService contractService;

    private static final int CHUNK_SIZE = 2000;

    private static final Map<String, String> INSURANCE_COMPANY_NAME_MAP =
            com.appdoggaebi.megaliferootback.common.constants.InsuranceConstants.INSURANCE_COMPANY_NAME_MAP;

    // ========== Infrastructure Methods ==========

    /** 본사DATA 여부 판별. null이나 빈값이면 기본값(bonsa) */
    private boolean isBonsa(String dataSource) {
        return !"saeobdan".equals(dataSource);
    }

    private String toPerformanceMonth(String dateStr) {
        if (dateStr == null || dateStr.isEmpty()) return null;
        String cleaned = dateStr.replace("-", "");
        return cleaned.length() >= 6 ? cleaned.substring(0, 6) : null;
    }

    private boolean isLifeInsurance(String partnerCompany) {
        return partnerCompany != null && partnerCompany.startsWith("ISR1");
    }

    private boolean isNonLifeInsurance(String partnerCompany) {
        return partnerCompany != null && partnerCompany.startsWith("ISR2");
    }


    /**
     * CommissionDetailEmployee 조회 (QueryDSL 청크 분할)
     * DB 레벨에서 commissionType='FC' 필터만 적용 (계약일자 필터 없음 = 한 달 전체)
     */
    private List<CommissionDetailEmployee> fetchCommissionDetails(
            String performanceMonth, Set<String> employeeCodes, String partnerCompany) {
        return statsQueryRepository.findCommissionDetails(performanceMonth, employeeCodes, partnerCompany,
                null, null);
    }

    /**
     * CommissionDetailEmployee 조회 (QueryDSL 청크 분할)
     * DB 레벨에서 commissionType='FC' + contractDate BETWEEN 필터 적용
     */
    private List<CommissionDetailEmployee> fetchCommissionDetails(
            String performanceMonth, Set<String> employeeCodes, String partnerCompany,
            String contractDateFrom, String contractDateTo) {
        return statsQueryRepository.findCommissionDetails(performanceMonth, employeeCodes, partnerCompany,
                contractDateFrom, contractDateTo);
    }

    /**
     * CommissionDetailEmployee 조회 (QueryDSL 청크 분할)
     * DB 레벨에서 commissionType='FC' + contractDate + insurerType + paymentMethod 필터 적용
     */
    private List<CommissionDetailEmployee> fetchCommissionDetails(
            String performanceMonth, Set<String> employeeCodes, String partnerCompany,
            String contractDateFrom, String contractDateTo,
            String insurerType, String paymentMethod) {
        return statsQueryRepository.findCommissionDetails(performanceMonth, employeeCodes, partnerCompany,
                contractDateFrom, contractDateTo, insurerType, paymentMethod);
    }

    /**
     * SyClosingEmployeeMaster → 사원코드별 조직계층 매핑.
     * 캐시 월도와 같으면 인메모리 조회 (DB 없음).
     */
    private Map<String, SyClosingEmployeeMaster> buildClosingEmpMap(String performanceMonth, Set<String> employeeCodes) {
        if (employeeCodes == null || employeeCodes.isEmpty()) return Collections.emptyMap();
        if (performanceMonth != null && performanceMonth.equals(closingDataCacheService.getLatestMonth())) {
            Map<String, SyClosingEmployeeMaster> fullMap = closingDataCacheService.getEmployeeMap();
            Map<String, SyClosingEmployeeMaster> result = new HashMap<>(employeeCodes.size());
            for (String code : employeeCodes) {
                SyClosingEmployeeMaster e = fullMap.get(code);
                if (e != null) result.put(code, e);
            }
            return result;
        }
        return statsQueryRepository.findClosingEmployeeMap(performanceMonth, employeeCodes);
    }

    /** 대량 사원 배치 조회 — 마감 캐시에서 사원명만 필요한 경우 DB 없이 처리 */
    private Map<String, Employee> batchFetchEmployees(Set<String> empCodes) {
        // 대부분 closingEmpMap에서 사원명을 가져오므로 여기는 폴백용
        return statsQueryRepository.findEmployeesByCode(empCodes);
    }

    /** 대량 계약마스터 배치 조회 (QueryDSL 청크 분할) */
    private Map<String, ContractMaster> batchFetchContracts(Set<String> policyNos) {
        return statsQueryRepository.findContractsByPolicyNumber(policyNos);
    }



    /**
     * 현재(최신월도) 캐시 기반 조직 사원코드 조회 — DB 쿼리 없음 (인메모리 BFS)
     * 0000000010=메가라이프(28개 회사 중 하나, 2700명), 전체조직 루트=0000000000
     */
    private Set<String> getOrgEmpCodesCurrent(String storeCode) {
        if (!StringUtils.hasText(storeCode)) return null;
        Set<String> empCodes = closingDataCacheService.getOrgEmployeeCodes(storeCode, true);
        return empCodes.isEmpty() ? null : empCodes;
    }

    /**
     * 계약마스터 기반 월납화보험료 계산 (SP VIEW 계산식 재현)
     * 월납:÷1, 2월납:÷2, 6월납:÷6, 연납/년납:÷12, 일시납:0
     */
    private long calcMonthlyNormalizedContract(ContractMaster c) {
        Long premium = c.getOriginalPremium();
        if (premium == null || premium == 0L) return 0L;
        String cycle = c.getPaymentCycle();
        if (cycle == null || "일시납".equals(cycle)) return 0L;
        int divisor;
        switch (cycle) {
            case "월납": divisor = 1; break;
            case "2월납": divisor = 2; break;
            case "3월납": divisor = 3; break;
            case "6월납": divisor = 6; break;
            case "연납": case "년납": divisor = 12; break;
            default: return 0L;
        }
        return premium / divisor;
    }

    private String calcPrevMonth(String performanceMonth) {
        if (performanceMonth == null || performanceMonth.length() < 6) return null;
        int year = Integer.parseInt(performanceMonth.substring(0, 4));
        int month = Integer.parseInt(performanceMonth.substring(4, 6));
        month--;
        if (month < 1) { month = 12; year--; }
        return String.format("%04d%02d", year, month);
    }

    private String calcLastDayOfMonth(String performanceMonth) {
        int year = Integer.parseInt(performanceMonth.substring(0, 4));
        int month = Integer.parseInt(performanceMonth.substring(4, 6));
        java.time.YearMonth ym = java.time.YearMonth.of(year, month);
        return String.format("%04d%02d%02d", year, month, ym.lengthOfMonth());
    }


    private int countDistinctPolicies(List<CommissionDetailEmployee> details) {
        return (int) details.stream()
                .map(d -> (d.getPartnerCompany() != null ? d.getPartnerCompany() : "") + "|" +
                        (d.getPolicyNumber() != null ? d.getPolicyNumber() : ""))
                .distinct()
                .count();
    }

    // ========== 업적총괄 (Controller에서 이관) ==========

    // 메트릭 인덱스 상수
    private static final int L_CNT = 0, L_MO = 1, L_FI = 2, L_MI = 3;
    private static final int N_CNT = 4, N_MO = 5, N_FI = 6, N_MI = 7;
    private static final int A_CNT = 8, A_PRM = 9, G_CNT = 10, G_PRM = 11;

    /** 월납화보험료 계산 (Dto0_ContractMaster용) */
    private long calcMonthlyPremiumDto(Dto0_ContractMaster c) {
        long premium = c.getOriginalPremium() != null ? c.getOriginalPremium() : 0;
        String cycle = c.getPaymentCycle() != null ? c.getPaymentCycle() : "";
        int divisor = getPaymentCycleDivisor(cycle);
        if (divisor == 0) return 0;
        return Math.round((double) premium / divisor);
    }

    /** 계약 1건 → 메트릭 배열에 누적 */
    private void addContractMetrics(long[] m, Dto0_ContractMaster c) {
        String isr = c.getInsuranceCompanyCode() != null ? c.getInsuranceCompanyCode() : "";
        String ct = c.getContractType() != null ? c.getContractType() : "";
        long premium = c.getFirstPremium() != null ? c.getFirstPremium() : 0;
        long monthlyP = calcMonthlyPremiumDto(c);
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
        String ct = e.getName() != null ? e.getName() : "";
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

    private String str(Map<String, Object> m, String key) {
        Object v = m.get(key);
        return v != null ? v.toString() : "";
    }

    /**
     * 업적총괄 — ContractService 기반 서버 집계 (Controller에서 이관)
     */
    public List<Map<String, Object>> aggregatePerformanceSummaryFromContracts(
            String storeCode, String contractDateFrom, String contractDateTo,
            String insurerCode, String insurerType, String orgLevel,
            String contractStatus, String employmentType, String productType,
            String paymentMethod, String employeeCode, String employeeName,
            String includeSubOrg, String dataSource) {

        // --- 1. 계약 조회 ---
        String resolvedInsurerCode = insurerCode;
        if ((resolvedInsurerCode == null || resolvedInsurerCode.isEmpty()) && insurerType != null) {
            if ("생보".equals(insurerType)) resolvedInsurerCode = "ISR1";
            else if ("손보".equals(insurerType)) resolvedInsurerCode = "ISR2";
        }
        boolean bonsa = !"saeobdan".equals(dataSource);
        String managementMode = "1"; // 수금사원 기준 (MegaNet 동일)
        String collectionEmpCode = employeeCode;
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
        return aggregatePerformanceSummary(contracts, orgEmployees, level, bonsa);
    }

    /** 계약 + 사원 → 조직별 집계 행 */
    private List<Map<String, Object>> aggregatePerformanceSummary(
            List<Dto0_ContractMaster> contracts,
            List<SyClosingEmployeeMaster> orgEmployees,
            String orgLevel, boolean bonsa) {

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

    private String getStoreNameFromClosing(Map<String, SyClosingEmployeeMaster> closingMap, String storeCode) {
        return closingMap.values().stream()
                .filter(ce -> storeCode.equals(ce.getBusinessUnitCode()))
                .map(SyClosingEmployeeMaster::getBusinessUnitName)
                .filter(Objects::nonNull)
                .findFirst()
                .orElse(storeCode);
    }

    // ========== Screen 4: 보험사별현황 ==========

    /**
     * 보험사별 현황 - CommissionDetailEmployee 기반, 조직계층×ISR 피벗
     * MegaNet TX: SalesInsuSiljukF_s
     * 파라미터: contractDateFrom, contractDateTo, storeCode, insurerCode
     */
    public List<Dto3_InsuranceStatus> getInsuranceStatus(String storeCode,
                                                        String contractDateFrom, String contractDateTo,
                                                        String insurerCode, String insurerType,
                                                        String contractStatus, String paymentMethod,
                                                        String productType, String employeeCode,
                                                        String employmentType, String dataSource) {
        log.debug("getInsuranceStatus - storeCode: {}, from: {}, to: {}, insurer: {}, insurerType: {}, " +
                        "contractStatus: {}, paymentMethod: {}, productType: {}, employeeCode: {}, employmentType: {}",
                storeCode, contractDateFrom, contractDateTo, insurerCode, insurerType,
                contractStatus, paymentMethod, productType, employeeCode, employmentType);

        String perfMonth = toPerformanceMonth(contractDateFrom);
        if (perfMonth == null) return List.of();

        String from = contractDateFrom != null ? contractDateFrom.replace("-", "") : null;
        String to = contractDateTo != null ? contractDateTo.replace("-", "") : null;

        // 사원코드: 현재 캐시만 (인메모리, DB 0회)
        Set<String> empCodes = getOrgEmpCodesCurrent(storeCode);

        // ContractMaster 기반 조회 — DB 레벨 필터: insurerType, contractStatus, productType
        long dbStart = System.currentTimeMillis();
        List<ContractMaster> currentCM = statsQueryRepository.findContractsForPerformance(
                empCodes, from, to,
                StringUtils.hasText(insurerCode) ? insurerCode : null,
                insurerType, contractStatus, productType, paymentMethod, null);
        long dbEnd = System.currentTimeMillis();
        log.info("[PERF-InsStatus] DB쿼리: {}ms, CM={}건", dbEnd - dbStart, currentCM.size());
        List<CommissionDetailEmployee> details = convertCMtoCDE(currentCM, empCodes, dataSource);
        log.info("getInsuranceStatus CM→CDE: CM={}건→CDE={}건 (dataSource={})", currentCM.size(), details.size(), dataSource);
        // 사번 필터 (convertCMtoCDE의 사원코드 배정 로직 의존 → Java 필터 유지)
        if (StringUtils.hasText(employeeCode)) {
            details = details.stream()
                    .filter(d -> employeeCode.equals(d.getEmployeeCode()))
                    .collect(Collectors.toList());
        }
        log.info("getInsuranceStatus 전체필터 후: {}건", details.size());

        long t0 = System.currentTimeMillis();
        // allClosingMap: empCodes 전체 대상 1회만 빌드 (closingEmpMap은 실적 있는 서브셋)
        Map<String, SyClosingEmployeeMaster> allClosingMap = buildClosingEmpMap(perfMonth, empCodes);
        long t1 = System.currentTimeMillis();
        log.info("[PERF-InsStatus] allClosingMap: {}ms, {}명", t1 - t0, allClosingMap.size());

        // 재적구분 필터 (재직/퇴직/휴직 — 마감 스냅샷 기반)
        if (StringUtils.hasText(employmentType)) {
            Set<String> filteredEmpCodes = new HashSet<>();
            for (Map.Entry<String, SyClosingEmployeeMaster> entry : allClosingMap.entrySet()) {
                SyClosingEmployeeMaster ce = entry.getValue();
                String resigned = ce.getResignedYn();
                boolean isResigned = "Y".equals(resigned) || "T".equals(resigned);
                if ("퇴직".equals(employmentType) && isResigned) {
                    filteredEmpCodes.add(entry.getKey());
                } else if ("재직".equals(employmentType) && !isResigned) {
                    filteredEmpCodes.add(entry.getKey());
                } else if ("휴직".equals(employmentType)) {
                    String empType = ce.getEmploymentTypeName();
                    if (empType != null && empType.contains("휴직")) {
                        filteredEmpCodes.add(entry.getKey());
                    }
                }
            }
            details = details.stream()
                    .filter(d -> filteredEmpCodes.contains(d.getEmployeeCode()))
                    .collect(Collectors.toList());
        }

        // contractMap: CM에서 직접 생성 (별도 batchFetch 불필요)
        Map<String, ContractMaster> contractMap = new HashMap<>();
        for (ContractMaster cm : currentCM) {
            if (cm.getPolicyNumber() != null && !cm.getPolicyNumber().isEmpty()) {
                contractMap.putIfAbsent(cm.getPolicyNumber(), cm);
            }
        }

        // 사원코드별 수수료상세 그룹핑
        Map<String, List<CommissionDetailEmployee>> empToDetails = details.stream()
                .filter(d -> StringUtils.hasText(d.getEmployeeCode()))
                .collect(Collectors.groupingBy(CommissionDetailEmployee::getEmployeeCode));

        // closingEmpMap: 실적 있는 사원만 (allClosingMap의 서브셋)
        Map<String, SyClosingEmployeeMaster> closingEmpMap = new HashMap<>(empToDetails.size());
        for (String ec : empToDetails.keySet()) {
            SyClosingEmployeeMaster ce = allClosingMap.get(ec);
            if (ce != null) closingEmpMap.put(ec, ce);
        }

        // 조직 계층 트리 구성 (보험사별현황용)
        long treeStart = System.currentTimeMillis();
        List<Dto3_InsuranceStatus> treeResult = buildInsuranceStatusTree(empToDetails, closingEmpMap, allClosingMap, storeCode, contractMap);
        long treeEnd = System.currentTimeMillis();
        log.info("[PERF-InsStatus] 트리빌드: {}ms, 결과={}행", treeEnd - treeStart, treeResult.size());
        return treeResult;
    }

    /**
     * 보험사별현황용 조직 계층 트리 빌드
     */
    private List<Dto3_InsuranceStatus> buildInsuranceStatusTree(
            Map<String, List<CommissionDetailEmployee>> empToDetails,
            Map<String, SyClosingEmployeeMaster> closingEmpMap,
            Map<String, SyClosingEmployeeMaster> allClosingMap,
            String storeCode,
            Map<String, ContractMaster> contractMap) {

        List<Dto3_InsuranceStatus> result = new ArrayList<>();

        // === 사전 인덱싱 (1회 O(n) 순회) ===
        // hqCode → Set<empCode>
        Map<String, Set<String>> empsByHQ = new LinkedHashMap<>();
        // hqCode|brCode → Set<empCode>
        Map<String, Set<String>> empsByBranch = new LinkedHashMap<>();
        // hqCode|brCode|ctCode → Set<empCode>
        Map<String, Set<String>> empsByCenter = new LinkedHashMap<>();
        // 본부 직할 사원 (지점 없거나 지점==본부)
        Map<String, Set<String>> hqDirectEmps = new LinkedHashMap<>();
        // 지점 직할 사원 (센터 없거나 센터==지점)
        Map<String, Set<String>> brDirectEmps = new LinkedHashMap<>();

        Map<String, String> hqNameMap = new LinkedHashMap<>();
        // hqCode → {brCode → brName}
        Map<String, Map<String, String>> branchNamesByHQ = new LinkedHashMap<>();
        // hqCode|brCode → {ctCode → ctName}
        Map<String, Map<String, String>> centerNamesByBranch = new LinkedHashMap<>();

        for (Map.Entry<String, SyClosingEmployeeMaster> entry : closingEmpMap.entrySet()) {
            String ec = entry.getKey();
            SyClosingEmployeeMaster ce = entry.getValue();
            String hq = ce.getHeadquartersCode();
            String br = ce.getSubBranchCode();
            String ct = ce.getColUnnamed2();

            if (!StringUtils.hasText(hq)) continue;

            hqNameMap.putIfAbsent(hq, ce.getHeadquartersName());
            empsByHQ.computeIfAbsent(hq, k -> new HashSet<>()).add(ec);

            boolean hasBranch = StringUtils.hasText(br) && !br.equals(hq);
            boolean hasCenter = hasBranch && StringUtils.hasText(ct) && !ct.equals(br);

            if (hasBranch) {
                String brKey = hq + "|" + br;
                empsByBranch.computeIfAbsent(brKey, k -> new HashSet<>()).add(ec);
                branchNamesByHQ.computeIfAbsent(hq, k -> new LinkedHashMap<>()).putIfAbsent(br, ce.getSubBranchName());

                if (hasCenter) {
                    String ctKey = hq + "|" + br + "|" + ct;
                    empsByCenter.computeIfAbsent(ctKey, k -> new HashSet<>()).add(ec);
                    centerNamesByBranch.computeIfAbsent(brKey, k -> new LinkedHashMap<>()).putIfAbsent(ct, ce.getName());
                } else {
                    brDirectEmps.computeIfAbsent(brKey, k -> new HashSet<>()).add(ec);
                }
            } else {
                hqDirectEmps.computeIfAbsent(hq, k -> new HashSet<>()).add(ec);
            }
        }

        // 전체 데이터
        List<CommissionDetailEmployee> allDetails = new ArrayList<>();
        for (List<CommissionDetailEmployee> v : empToDetails.values()) {
            allDetails.addAll(v);
        }

        // 1. 사업단 합계 (레벨 1)
        Dto3_InsuranceStatus buTotal = buildInsuranceStatusRow(allDetails, 1, storeCode, contractMap);
        buTotal.setBusinessUnitCode(storeCode);
        buTotal.setBusinessUnit(getStoreNameFromClosing(allClosingMap, storeCode));
        result.add(buTotal);

        // 2. 본부별 트리 전개
        for (Map.Entry<String, String> hqEntry : hqNameMap.entrySet()) {
            String hqCode = hqEntry.getKey();
            String hqName = hqEntry.getValue();

            Set<String> hqEmps = empsByHQ.get(hqCode);
            if (hqEmps == null || hqEmps.isEmpty()) continue;

            List<CommissionDetailEmployee> hqDetails = collectDetails(hqEmps, empToDetails);
            if (hqDetails.isEmpty()) continue;

            // 본부 합계 (레벨 2)
            Dto3_InsuranceStatus hqTotal = buildInsuranceStatusRow(hqDetails, 2, hqCode, contractMap);
            hqTotal.setBusinessUnitCode(storeCode);
            hqTotal.setBusinessUnit(getStoreNameFromClosing(allClosingMap, storeCode));
            hqTotal.setHeadquartersCode(hqCode);
            hqTotal.setHeadquartersName(hqName);
            result.add(hqTotal);

            // 본부 직할 사원 (레벨 7)
            Set<String> directEmps = hqDirectEmps.get(hqCode);
            if (directEmps != null) {
                for (String ec : directEmps) {
                    List<CommissionDetailEmployee> empDetails = empToDetails.getOrDefault(ec, Collections.emptyList());
                    if (empDetails.isEmpty()) continue;
                    SyClosingEmployeeMaster ce = closingEmpMap.get(ec);
                    Dto3_InsuranceStatus empRow = buildInsuranceStatusRow(empDetails, 7,
                            ce != null ? ce.getDirectStoreCode() : null, contractMap);
                    empRow.setBusinessUnitCode(storeCode);
                    empRow.setHeadquartersCode(hqCode);
                    empRow.setHeadquartersName(hqName);
                    empRow.setEmployeeCode(ec);
                    empRow.setEmployeeName(ce != null ? ce.getEmployeeName() : ec);
                    result.add(empRow);
                }
            }

            // 지점별
            Map<String, String> branches = branchNamesByHQ.getOrDefault(hqCode, Collections.emptyMap());
            for (Map.Entry<String, String> brEntry : branches.entrySet()) {
                String brCode = brEntry.getKey();
                String brName = brEntry.getValue();
                String brKey = hqCode + "|" + brCode;

                Set<String> brEmps = empsByBranch.get(brKey);
                if (brEmps == null || brEmps.isEmpty()) continue;

                List<CommissionDetailEmployee> brDetails = collectDetails(brEmps, empToDetails);
                if (brDetails.isEmpty()) continue;

                // 지점 합계 (레벨 4)
                Dto3_InsuranceStatus brTotal = buildInsuranceStatusRow(brDetails, 4, brCode, contractMap);
                brTotal.setBusinessUnitCode(storeCode);
                brTotal.setHeadquartersCode(hqCode);
                brTotal.setHeadquartersName(hqName);
                brTotal.setBranchCode(brCode);
                brTotal.setBranchName(brName);
                result.add(brTotal);

                // 센터별
                Map<String, String> centers = centerNamesByBranch.getOrDefault(brKey, Collections.emptyMap());
                for (Map.Entry<String, String> ctEntry : centers.entrySet()) {
                    String ctCode = ctEntry.getKey();
                    String ctName = ctEntry.getValue();
                    String ctKey = brKey + "|" + ctCode;

                    Set<String> ctEmps = empsByCenter.get(ctKey);
                    if (ctEmps == null || ctEmps.isEmpty()) continue;

                    List<CommissionDetailEmployee> ctDetails = collectDetails(ctEmps, empToDetails);
                    if (ctDetails.isEmpty()) continue;

                    // 센터 합계 (레벨 5)
                    Dto3_InsuranceStatus ctTotal = buildInsuranceStatusRow(ctDetails, 5, ctCode, contractMap);
                    ctTotal.setBusinessUnitCode(storeCode);
                    ctTotal.setHeadquartersCode(hqCode);
                    ctTotal.setHeadquartersName(hqName);
                    ctTotal.setBranchCode(brCode);
                    ctTotal.setBranchName(brName);
                    ctTotal.setCenterCode(ctCode);
                    ctTotal.setCenterName(ctName);
                    result.add(ctTotal);

                    // 센터 소속 사원 (레벨 7)
                    for (String ec : ctEmps) {
                        List<CommissionDetailEmployee> empDetails = empToDetails.getOrDefault(ec, Collections.emptyList());
                        if (empDetails.isEmpty()) continue;
                        SyClosingEmployeeMaster ce = closingEmpMap.get(ec);
                        Dto3_InsuranceStatus empRow = buildInsuranceStatusRow(empDetails, 7,
                                ce != null ? ce.getDirectStoreCode() : null, contractMap);
                        empRow.setBusinessUnitCode(storeCode);
                        empRow.setHeadquartersCode(hqCode);
                        empRow.setHeadquartersName(hqName);
                        empRow.setBranchCode(brCode);
                        empRow.setBranchName(brName);
                        empRow.setCenterCode(ctCode);
                        empRow.setCenterName(ctName);
                        empRow.setEmployeeCode(ec);
                        empRow.setEmployeeName(ce != null ? ce.getEmployeeName() : ec);
                        result.add(empRow);
                    }
                }

                // 지점 직할 사원 (센터 없이 지점에 직접 소속)
                Set<String> brDirect = brDirectEmps.get(brKey);
                if (brDirect != null) {
                    for (String ec : brDirect) {
                        List<CommissionDetailEmployee> empDetails = empToDetails.getOrDefault(ec, Collections.emptyList());
                        if (empDetails.isEmpty()) continue;
                        SyClosingEmployeeMaster ce = closingEmpMap.get(ec);
                        Dto3_InsuranceStatus empRow = buildInsuranceStatusRow(empDetails, 7,
                                ce != null ? ce.getDirectStoreCode() : null, contractMap);
                        empRow.setBusinessUnitCode(storeCode);
                        empRow.setHeadquartersCode(hqCode);
                        empRow.setHeadquartersName(hqName);
                        empRow.setBranchCode(brCode);
                        empRow.setBranchName(brName);
                        empRow.setEmployeeCode(ec);
                        empRow.setEmployeeName(ce != null ? ce.getEmployeeName() : ec);
                        result.add(empRow);
                    }
                }
            }
        }

        return result;
    }

    /** empCodes에 해당하는 details를 모아서 반환 */
    private List<CommissionDetailEmployee> collectDetails(Set<String> empCodes,
                                                          Map<String, List<CommissionDetailEmployee>> empToDetails) {
        List<CommissionDetailEmployee> result = new ArrayList<>();
        for (String ec : empCodes) {
            List<CommissionDetailEmployee> d = empToDetails.get(ec);
            if (d != null) result.addAll(d);
        }
        return result;
    }

    private Dto3_InsuranceStatus buildInsuranceStatusRow(List<CommissionDetailEmployee> details, int level, String storeCode,
                                                        Map<String, ContractMaster> contractMap) {
        Dto3_InsuranceStatus dto = new Dto3_InsuranceStatus();
        dto.setStoreLevel(level);
        dto.setStoreCode(storeCode);

        // 단일 패스: 전체/생보/손보/ISR별 동시 집계
        long totalFirstP = 0, totalMonthlyP = 0, totalConv = 0;
        long lifeFirstP = 0, lifeMonthlyP = 0, lifeConv = 0;
        long nlFirstP = 0, nlMonthlyP = 0, nlConv = 0;
        Set<String> totalPolicies = new HashSet<>(), lifePolicies = new HashSet<>(), nlPolicies = new HashSet<>();
        Map<String, long[]> isrAgg = new LinkedHashMap<>(); // [firstP, monthlyP, conv]
        Map<String, Set<String>> isrPolicies = new LinkedHashMap<>();

        for (CommissionDetailEmployee d : details) {
            long paid = d.getPaidPremium() != null ? d.getPaidPremium() : 0L;
            long conv = d.getConvertedPremium() != null ? d.getConvertedPremium() : 0L;
            long monthly = calcMonthlyNormalized(d, contractMap);
            String pc = d.getPartnerCompany();
            String policyKey = (pc != null ? pc : "") + "|" + (d.getPolicyNumber() != null ? d.getPolicyNumber() : "");

            totalFirstP += paid;
            totalMonthlyP += monthly;
            totalConv += conv;
            totalPolicies.add(policyKey);

            if (isLifeInsurance(pc)) {
                lifeFirstP += paid; lifeMonthlyP += monthly; lifeConv += conv;
                lifePolicies.add(policyKey);
            } else if (isNonLifeInsurance(pc)) {
                nlFirstP += paid; nlMonthlyP += monthly; nlConv += conv;
                nlPolicies.add(policyKey);
            }

            if (StringUtils.hasText(pc)) {
                isrPolicies.computeIfAbsent(pc, k -> new HashSet<>()).add(policyKey);
                long[] agg = isrAgg.computeIfAbsent(pc, k -> new long[3]);
                agg[0] += paid;
                agg[1] += monthly;
                agg[2] += conv;
            }
        }

        dto.setTotalCount(totalPolicies.size());
        dto.setTotalFirstPremium(totalFirstP);
        dto.setTotalMonthlyPremium(totalMonthlyP);
        dto.setTotalConverted(totalConv);

        dto.setLifeCount(lifePolicies.size());
        dto.setLifeFirstPremium(lifeFirstP);
        dto.setLifeMonthlyPremium(lifeMonthlyP);
        dto.setLifeConverted(lifeConv);

        dto.setNonLifeCount(nlPolicies.size());
        dto.setNonLifeFirstPremium(nlFirstP);
        dto.setNonLifeMonthlyPremium(nlMonthlyP);
        dto.setNonLifeConverted(nlConv);

        // ISR별 집계
        Map<String, Dto3_InsuranceStatus.InsuranceMetrics> isrMap = new LinkedHashMap<>();
        for (Map.Entry<String, long[]> isrEntry : isrAgg.entrySet()) {
            Dto3_InsuranceStatus.InsuranceMetrics metrics = new Dto3_InsuranceStatus.InsuranceMetrics();
            long[] agg = isrEntry.getValue();
            Set<String> policies = isrPolicies.get(isrEntry.getKey());
            metrics.setCount(policies != null ? policies.size() : 0);
            metrics.setFirstPremium(agg[0]);
            metrics.setMonthlyPremium(agg[1]);
            metrics.setConverted(agg[2]);
            isrMap.put(isrEntry.getKey(), metrics);
        }
        dto.setInsuranceData(isrMap);

        return dto;
    }

    // ========== Screen 5: 월별업적현황 ==========

    /**
     * 월별 실적 - CommissionDetailEmployee 기반, 월별×ISR 피벗
     * MegaNet TX: SalesmonthSiljukF_s
     * 파라미터: contractDateFrom, contractDateTo, storeCode, insurerCode
     */
    public List<Dto4_MonthlyPerformance> getMonthlyPerformance(String storeCode,
                                                              String contractDateFrom, String contractDateTo,
                                                              String insurerCode, String insurerType,
                                                              String productType, String contractStatus,
                                                              String employmentType, String paymentMethod,
                                                              String employeeCode, String dataSource) {
        log.debug("getMonthlyPerformance - storeCode: {}, from: {}, to: {}, insurer: {}, insurerType: {}, " +
                        "productType: {}, contractStatus: {}, employmentType: {}, paymentMethod: {}, employeeCode: {}",
                storeCode, contractDateFrom, contractDateTo, insurerCode, insurerType,
                productType, contractStatus, employmentType, paymentMethod, employeeCode);

        if (!StringUtils.hasText(contractDateFrom)) return List.of();
        String from = contractDateFrom.replace("-", "");
        String to = StringUtils.hasText(contractDateTo) ? contractDateTo.replace("-", "") : from;

        // 날짜 범위에서 월도 범위 도출
        String monthFrom = from.substring(0, 6);
        String monthTo = to.length() >= 6 ? to.substring(0, 6) : monthFrom;
        List<String> months = generateMonthRange(monthFrom, monthTo);

        // 사원코드: 현재 캐시만 (인메모리, DB 0회)
        Set<String> empCodes = getOrgEmpCodesCurrent(storeCode);
        if (empCodes == null) empCodes = new HashSet<>();
        log.info("[PERF-MonthlyPerf] empCodes: {}명", empCodes.size());

        // 재적구분 필터 (최신 월도 스냅샷 기준 1회)
        if (StringUtils.hasText(employmentType)) {
            String latestMonth = months.get(months.size() - 1);
            Map<String, SyClosingEmployeeMaster> closingMap = buildClosingEmpMap(latestMonth, empCodes);
            Set<String> filteredEmpCodes = new HashSet<>();
            for (Map.Entry<String, SyClosingEmployeeMaster> entry : closingMap.entrySet()) {
                SyClosingEmployeeMaster ce = entry.getValue();
                String resigned = ce.getResignedYn();
                boolean isResigned = "Y".equals(resigned) || "T".equals(resigned);
                if ("퇴직".equals(employmentType) && isResigned) {
                    filteredEmpCodes.add(entry.getKey());
                } else if ("재직".equals(employmentType) && !isResigned) {
                    filteredEmpCodes.add(entry.getKey());
                } else if ("휴직".equals(employmentType)) {
                    String empType = ce.getEmploymentTypeName();
                    if (empType != null && empType.contains("휴직")) {
                        filteredEmpCodes.add(entry.getKey());
                    }
                }
            }
            empCodes = filteredEmpCodes;
        }

        // 전체 기간 1회 쿼리
        long queryStart = System.currentTimeMillis();
        List<ContractMaster> allCM = statsQueryRepository.findContractsForPerformance(
                empCodes, from, to,
                StringUtils.hasText(insurerCode) ? insurerCode : null,
                insurerType, contractStatus, productType, paymentMethod, employeeCode);
        log.info("[PERF-MonthlyPerf] 전체 기간 1회 쿼리: {}건, {}ms (empCodes={})",
                allCM.size(), System.currentTimeMillis() - queryStart, empCodes.size());

        // contractDate 기준 월별 분류
        Map<String, List<ContractMaster>> cmByMonth = new HashMap<>();
        for (ContractMaster cm : allCM) {
            String cd = cm.getContractDate();
            if (cd != null && cd.length() >= 6) {
                cmByMonth.computeIfAbsent(cd.substring(0, 6), k -> new ArrayList<>()).add(cm);
            }
        }

        // contractMap 전체 생성 (월납화 계산용)
        Map<String, ContractMaster> contractMap = new HashMap<>();
        for (ContractMaster cm : allCM) {
            if (cm.getPolicyNumber() != null && !cm.getPolicyNumber().isEmpty()) {
                contractMap.putIfAbsent(cm.getPolicyNumber(), cm);
            }
        }

        // 월별 집계 — CM 직접 단일 패스 (convertCMtoCDE 제거)
        boolean bonsa = isBonsa(dataSource);
        List<Dto4_MonthlyPerformance> result = new ArrayList<>();
        for (String month : months) {
            List<ContractMaster> monthCM = cmByMonth.getOrDefault(month, Collections.emptyList());

            Dto4_MonthlyPerformance dto = new Dto4_MonthlyPerformance();
            dto.setPerformanceMonth(month);
            dto.setLabel(month.substring(0, 4) + "-" + month.substring(4, 6));

            // 단일 패스: 전체/생보/손보/ISR별 동시 집계
            long totalFirstP = 0, totalMonthlyP = 0, totalConv = 0;
            long lifeFirstP = 0, lifeMonthlyP = 0, lifeConv = 0;
            long nlFirstP = 0, nlMonthlyP = 0, nlConv = 0;
            Set<String> totalPolicies = new HashSet<>(), lifePolicies = new HashSet<>(), nlPolicies = new HashSet<>();
            Map<String, long[]> isrAgg = new LinkedHashMap<>();
            Map<String, Set<String>> isrPolicies = new LinkedHashMap<>();

            for (ContractMaster cm : monthCM) {
                String empCode = resolveEmpCode(cm, empCodes, bonsa);
                if (empCode == null) continue;

                long paid = cm.getFirstPremium() != null ? cm.getFirstPremium() : 0L;
                long conv = bonsa ? 0L : (cm.getTotalConvertedPremium() != null ? cm.getTotalConvertedPremium() : 0L);
                long monthly = calcMonthlyNormalizedFromCM(cm);
                String pc = cm.getInsuranceCompanyCode();
                String policyKey = (pc != null ? pc : "") + "|" + (cm.getPolicyNumber() != null ? cm.getPolicyNumber() : "");

                totalFirstP += paid; totalMonthlyP += monthly; totalConv += conv;
                totalPolicies.add(policyKey);

                if (isLifeInsurance(pc)) {
                    lifeFirstP += paid; lifeMonthlyP += monthly; lifeConv += conv;
                    lifePolicies.add(policyKey);
                } else if (isNonLifeInsurance(pc)) {
                    nlFirstP += paid; nlMonthlyP += monthly; nlConv += conv;
                    nlPolicies.add(policyKey);
                }

                if (StringUtils.hasText(pc)) {
                    isrPolicies.computeIfAbsent(pc, k -> new HashSet<>()).add(policyKey);
                    long[] agg = isrAgg.computeIfAbsent(pc, k -> new long[3]);
                    agg[0] += paid; agg[1] += monthly; agg[2] += conv;
                }
            }

            dto.setTotalCount(totalPolicies.size());
            dto.setTotalFirstPremium(totalFirstP);
            dto.setTotalMonthlyPremium(totalMonthlyP);
            dto.setTotalConverted(totalConv);

            dto.setLifeCount(lifePolicies.size());
            dto.setLifeFirstPremium(lifeFirstP);
            dto.setLifeMonthlyPremium(lifeMonthlyP);
            dto.setLifeConverted(lifeConv);

            dto.setNonLifeCount(nlPolicies.size());
            dto.setNonLifeFirstPremium(nlFirstP);
            dto.setNonLifeMonthlyPremium(nlMonthlyP);
            dto.setNonLifeConverted(nlConv);

            Map<String, Dto3_InsuranceStatus.InsuranceMetrics> isrMap = new LinkedHashMap<>();
            for (Map.Entry<String, long[]> isrEntry : isrAgg.entrySet()) {
                Dto3_InsuranceStatus.InsuranceMetrics metrics = new Dto3_InsuranceStatus.InsuranceMetrics();
                long[] agg = isrEntry.getValue();
                Set<String> policies = isrPolicies.get(isrEntry.getKey());
                metrics.setCount(policies != null ? policies.size() : 0);
                metrics.setFirstPremium(agg[0]);
                metrics.setMonthlyPremium(agg[1]);
                metrics.setConverted(agg[2]);
                isrMap.put(isrEntry.getKey(), metrics);
            }
            dto.setInsuranceData(isrMap);

            result.add(dto);
        }

        return result;
    }

    /**
     * 납입주기별 월납화보험료 계산.
     * 월납=납입보험료, 연납=납입보험료/12, 일시납=0 등.
     */
    /**
     * ContractMaster → CDE 변환 (기존 호환: 본사DATA = 수금사원 우선, 환산=0)
     */
    private List<CommissionDetailEmployee> convertCMtoCDE(List<ContractMaster> cmRecords, Set<String> empCodes) {
        return convertCMtoCDE(cmRecords, empCodes, "bonsa");
    }

    /**
     * ContractMaster → CDE 변환
     * @param dataSource "bonsa"=수금사원 우선+환산0, "saeobdan"=모집사원 우선+환산실제값
     */
    private List<CommissionDetailEmployee> convertCMtoCDE(List<ContractMaster> cmRecords, Set<String> empCodes, String dataSource) {
        boolean bonsa = isBonsa(dataSource);
        List<CommissionDetailEmployee> result = new ArrayList<>();
        for (ContractMaster cm : cmRecords) {
            String collEmp = cm.getCollectionEmployeeCode();
            String recEmp = cm.getRecruitEmployeeCode();
            String primary = bonsa ? collEmp : recEmp;
            String secondary = bonsa ? recEmp : collEmp;

            String empCode = null;
            if (empCodes != null) {
                if (StringUtils.hasText(primary) && empCodes.contains(primary)) {
                    empCode = primary;
                } else if (StringUtils.hasText(secondary) && empCodes.contains(secondary)) {
                    empCode = secondary;
                }
                // empCodes에 매칭 안 되면 제외 (조직 외부 사원의 계약 배제)
                if (empCode == null) continue;
            } else {
                // empCodes=null (전체 조회) → primary 우선 배정
                empCode = StringUtils.hasText(primary) ? primary : secondary;
            }
            if (empCode == null || empCode.isEmpty()) continue;

            // 환산보험료: 본사DATA=0, 사업단DATA=실제값
            Long convertedP = bonsa ? 0L : (cm.getTotalConvertedPremium() != null ? cm.getTotalConvertedPremium() : 0L);

            CommissionDetailEmployee cde = CommissionDetailEmployee.builder()
                    .performanceMonth("")
                    .employeeCode(empCode)
                    .headquartersCode("")
                    .branchCode("")
                    .subBranchCode("")
                    .centerCode("")
                    .teamCode("")
                    .commissionName("")
                    .partnerCompany(cm.getInsuranceCompanyCode())
                    .policyNumber(cm.getPolicyNumber())
                    .installment(0)
                    .commissionType("FC")
                    .paymentType("")
                    .commissionAggregationType("")
                    .collectionEmployeeCode(cm.getCollectionEmployeeCode())
                    .productCategory(cm.getContractType())  // 계약구분: 장기/일반/자동차
                    .productInsuranceType(cm.getInsuranceTypeCode())  // 보종코드
                    .paidPremium(cm.getFirstPremium())  // 초회보험료
                    .convertedPremium(convertedP)  // 환산보험료
                    .contractDate(cm.getContractDate())
                    .contractStatus(cm.getContractStatus())
                    .build();
            result.add(cde);
        }
        return result;
    }

    private long calcMonthlyNormalized(CommissionDetailEmployee d, Map<String, ContractMaster> contractMap) {
        long paid = d.getPaidPremium() != null ? d.getPaidPremium() : 0L;
        if (paid == 0) return 0;
        String policyNo = d.getPolicyNumber();
        ContractMaster cm = (policyNo != null) ? contractMap.get(policyNo) : null;
        String cycle = (cm != null) ? cm.getPaymentCycle() : null;
        int divisor = getPaymentCycleDivisor(cycle);
        if (divisor == 0) return 0; // 일시납 → 월납화=0
        return paid / divisor;
    }

    private int getPaymentCycleDivisor(String paymentCycle) {
        if (paymentCycle == null) return 1;
        switch (paymentCycle) {
            case "월납": return 1;
            case "2월납": return 2;
            case "3월납": return 3;
            case "6월납": return 6;
            case "연납": case "년납": return 12;
            case "일시납": return 0;
            default: return 1;
        }
    }

    /** CM에서 직접 empCode를 resolve — convertCMtoCDE의 empCode 매칭 로직과 동일 */
    private String resolveEmpCode(ContractMaster cm, Set<String> empCodes, boolean bonsa) {
        String collEmp = cm.getCollectionEmployeeCode();
        String recEmp = cm.getRecruitEmployeeCode();
        String primary = bonsa ? collEmp : recEmp;
        String secondary = bonsa ? recEmp : collEmp;

        if (empCodes != null && !empCodes.isEmpty()) {
            if (StringUtils.hasText(primary) && empCodes.contains(primary)) return primary;
            if (StringUtils.hasText(secondary) && empCodes.contains(secondary)) return secondary;
            return null;
        }
        return StringUtils.hasText(primary) ? primary : (StringUtils.hasText(secondary) ? secondary : null);
    }

    /** CM에서 직접 월납화보험료 계산 — calcMonthlyNormalized와 동일 로직, contractMap 불필요 */
    private long calcMonthlyNormalizedFromCM(ContractMaster cm) {
        long paid = cm.getFirstPremium() != null ? cm.getFirstPremium() : 0L;
        if (paid == 0) return 0;
        int divisor = getPaymentCycleDivisor(cm.getPaymentCycle());
        if (divisor == 0) return 0;
        return paid / divisor;
    }

    private List<String> generateMonthRange(String from, String to) {
        List<String> months = new ArrayList<>();
        int yearFrom = Integer.parseInt(from.substring(0, 4));
        int monthFrom = Integer.parseInt(from.substring(4, 6));
        int yearTo = Integer.parseInt(to.substring(0, 4));
        int monthTo = Integer.parseInt(to.substring(4, 6));

        int y = yearFrom, m = monthFrom;
        while (y < yearTo || (y == yearTo && m <= monthTo)) {
            months.add(String.format("%04d%02d", y, m));
            m++;
            if (m > 12) { m = 1; y++; }
        }
        return months;
    }

    // ========== Screen 6: 부문별업적순위 ==========

    /**
     * 부서별 순위 - CommissionDetailEmployee 기반, 사원별 집계 후 순위.
     * MegaNet TX_NAME: PartialAchievementRank_s
     */
    public List<Dto5_DeptRanking> getDeptRanking(String storeCode, String contractDateFrom,
                                                String contractDateTo, String insurerCode,
                                                String insurerType, String contractStatus,
                                                String paymentMethod, String productType,
                                                String dataSource) {
        log.debug("getDeptRanking - storeCode: {}, from: {}, to: {}, insurer: {}, insurerType: {}, " +
                        "contractStatus: {}, paymentMethod: {}, productType: {}",
                storeCode, contractDateFrom, contractDateTo, insurerCode, insurerType,
                contractStatus, paymentMethod, productType);

        long t0 = System.currentTimeMillis();
        if (!StringUtils.hasText(contractDateFrom)) return List.of();
        String perfMonth = toPerformanceMonth(contractDateFrom);
        if (perfMonth == null) return List.of();

        String from = contractDateFrom.replace("-", "");
        String to = StringUtils.hasText(contractDateTo) ? contractDateTo.replace("-", "") : from;
        // YYYYMM → YYYYMMDD 변환
        if (from.length() == 6) from = from + "01";
        String toMonth = to.length() == 6 ? to : to.substring(0, 6);
        String toForContracts = calcLastDayOfMonth(toMonth);

        // 사원코드: 현재 캐시만 (인메모리, DB 0회)
        Set<String> empCodes = getOrgEmpCodesCurrent(storeCode);
        long t1 = System.currentTimeMillis();
        log.info("[PERF-DeptRank] empCodes: {}ms, {}명",
                t1 - t0, empCodes != null ? empCodes.size() : "null(전체)");

        // ContractMaster 기반 조회 — DB 레벨 필터: insurerCode, insurerType, productType
        String resolvedInsurerType = StringUtils.hasText(insurerCode) ? null : insurerType;
        List<ContractMaster> currentCM = statsQueryRepository.findContractsForRanking(empCodes, from, toForContracts, true,
                StringUtils.hasText(insurerCode) ? insurerCode : null, resolvedInsurerType, productType);
        long t3 = System.currentTimeMillis();
        log.info("[PERF-DeptRank] findContractsForRanking: {}ms, CM={}건", t3 - t1, currentCM.size());

        // CM → empCode 직접 resolve 후 사원별 그룹핑 (convertCMtoCDE 제거)
        boolean bonsa = isBonsa(dataSource);
        Map<String, List<ContractMaster>> empToCM = new HashMap<>();
        for (ContractMaster cm : currentCM) {
            String empCode = resolveEmpCode(cm, empCodes, bonsa);
            if (empCode != null) {
                empToCM.computeIfAbsent(empCode, k -> new ArrayList<>()).add(cm);
            }
        }
        Set<String> allEmpCodes = empToCM.keySet();
        log.info("[PERF-DeptRank] CM→사원 매핑: {}건→{}명 (dataSource={})", currentCM.size(), allEmpCodes.size(), dataSource);

        // 마감스냅샷 조직 매핑
        Map<String, SyClosingEmployeeMaster> closingEmpMap = buildClosingEmpMap(perfMonth, allEmpCodes);
        long t4 = System.currentTimeMillis();
        log.info("[PERF-DeptRank] buildClosingEmpMap: {}ms", t4 - t3);

        // 조직 필터: storeCode 하위 조직 소속 사원만 유지 (타 사업단 제거)
        if (StringUtils.hasText(storeCode) && !closingEmpMap.isEmpty()) {
            Set<String> orgDescendants = closingDataCacheService.getOrgStoreCodesForMonth(storeCode, perfMonth);
            if (!orgDescendants.isEmpty()) {
                closingEmpMap.entrySet().removeIf(e -> {
                    String empStore = e.getValue().getDirectStoreCode();
                    return empStore == null || !orgDescendants.contains(empStore);
                });
            }
        }

        // closingEmpMap에 없는 사원만 DB 조회 (대부분 closingEmpMap에 있으므로 DB 라운드트립 최소화)
        Set<String> missingEmps = new HashSet<>();
        for (String ec : allEmpCodes) {
            if (!closingEmpMap.containsKey(ec)) missingEmps.add(ec);
        }
        Map<String, Employee> empMap = missingEmps.isEmpty() ? Collections.emptyMap() : batchFetchEmployees(missingEmps);
        long t5 = System.currentTimeMillis();
        log.info("[PERF-DeptRank] batchFetchEmployees: {}ms (only {} missing)", t5 - t4, missingEmps.size());

        // 사원별 집계 (CM 직접 순회 — CDE 생성 없음)
        List<Dto5_DeptRanking> rankings = new ArrayList<>();
        for (Map.Entry<String, List<ContractMaster>> entry : empToCM.entrySet()) {
            String empCode = entry.getKey();
            if (!closingEmpMap.containsKey(empCode)) continue; // 조직 필터 후 잔류 사원만

            List<ContractMaster> empCMs = entry.getValue();
            SyClosingEmployeeMaster ce = closingEmpMap.get(empCode);
            Employee emp = empMap.get(empCode);

            Dto5_DeptRanking dto = new Dto5_DeptRanking();
            dto.setEmployeeCode(empCode);

            if (ce != null) {
                dto.setBusinessUnitCode(ce.getBusinessUnitCode());
                dto.setBusinessUnit(ce.getBusinessUnitName());
                dto.setHeadquartersCode(ce.getHeadquartersCode());
                dto.setHeadquarters(ce.getHeadquartersName());
                dto.setBranchCode(ce.getSubBranchCode());
                dto.setBranch(ce.getSubBranchName());
                dto.setCenter(ce.getName());
                dto.setEmployeeName(ce.getEmployeeName());
            } else if (emp != null) {
                dto.setEmployeeName(emp.getEmployeeName());
            }

            // 생보/손보/자동차/일반 분류 집계 — CM 직접 순회
            long lifeMonthlyP = 0, lifeFirstP = 0, lifeMonthlyIns = 0, lifeConv = 0;
            long nlMonthlyP = 0, nlFirstP = 0, nlMonthlyIns = 0, nlConv = 0;
            long autoMonthlyP = 0, autoFirstP = 0;
            long genMonthlyP = 0, genFirstP = 0;
            long totalConv = 0;
            Set<String> totalPolicies = new HashSet<>();
            Set<String> lifePolicies = new HashSet<>(), nlPolicies = new HashSet<>();
            Set<String> autoPolicies = new HashSet<>(), genPolicies = new HashSet<>();

            for (ContractMaster cm : empCMs) {
                String pc = cm.getInsuranceCompanyCode();
                String prodCat = cm.getContractType();
                long paidP = cm.getFirstPremium() != null ? cm.getFirstPremium() : 0L;
                long convP = bonsa ? 0L : (cm.getTotalConvertedPremium() != null ? cm.getTotalConvertedPremium() : 0L);
                long monthlyNorm = calcMonthlyNormalizedFromCM(cm);
                String policyKey = (pc != null ? pc : "") + "|" + (cm.getPolicyNumber() != null ? cm.getPolicyNumber() : "");
                totalConv += convP;
                totalPolicies.add(policyKey);

                boolean isAuto = prodCat != null && prodCat.contains("자동차");
                boolean isGen = prodCat != null && prodCat.contains("일반");

                if (isAuto) {
                    autoMonthlyP += monthlyNorm; autoFirstP += paidP; autoPolicies.add(policyKey);
                } else if (isGen) {
                    genMonthlyP += monthlyNorm; genFirstP += paidP; genPolicies.add(policyKey);
                } else if (isLifeInsurance(pc)) {
                    lifeMonthlyP += monthlyNorm; lifeFirstP += paidP; lifeMonthlyIns += paidP; lifeConv += convP;
                    lifePolicies.add(policyKey);
                } else if (isNonLifeInsurance(pc)) {
                    nlMonthlyP += monthlyNorm; nlFirstP += paidP; nlMonthlyIns += paidP; nlConv += convP;
                    nlPolicies.add(policyKey);
                }
            }

            long totalMonthlyP = lifeMonthlyP + nlMonthlyP + autoMonthlyP + genMonthlyP;
            long totalFirstP = lifeFirstP + nlFirstP + autoFirstP + genFirstP;

            dto.setTotalCount(totalPolicies.size());
            dto.setTotalMonthlyPremium(totalMonthlyP);
            dto.setTotalFirstPremium(totalFirstP);
            dto.setTotalPremium(totalFirstP);
            dto.setTotalConverted(totalConv);

            dto.setLifeCount(lifePolicies.size());
            dto.setLifeMonthlyPremium(lifeMonthlyP);
            dto.setLifeFirstPremium(lifeFirstP);
            dto.setLifeMonthlyInsurance(lifeMonthlyIns);
            dto.setLifeConverted(lifeConv);

            dto.setNonLifeCount(nlPolicies.size());
            dto.setNonLifeMonthlyPremium(nlMonthlyP);
            dto.setNonLifeFirstPremium(nlFirstP);
            dto.setNonLifeMonthlyInsurance(nlMonthlyIns);
            dto.setNonLifeConverted(nlConv);

            dto.setAutoCount(autoPolicies.size());
            dto.setAutoMonthlyPremium(autoMonthlyP);
            dto.setAutoFirstPremium(autoFirstP);

            dto.setGeneralCount(genPolicies.size());
            dto.setGeneralMonthlyPremium(genMonthlyP);
            dto.setGeneralFirstPremium(genFirstP);

            rankings.add(dto);
        }

        rankings.sort(Comparator.comparing(Dto5_DeptRanking::getTotalCount,
                Comparator.nullsLast(Comparator.reverseOrder())));

        // 순위 부여
        AtomicInteger rankCounter = new AtomicInteger(1);
        rankings.forEach(dto -> dto.setRank(rankCounter.getAndIncrement()));

        log.info("[PERF-DeptRank] 총={}ms, empResolve={}ms, CM={}ms, closingMap={}ms, empMap={}ms, 결과={}행",
                System.currentTimeMillis() - t0, t1 - t0, t3 - t1, t4 - t3, t5 - t4, rankings.size());
        return rankings;
    }


    // ========== 보험사별 실적순위 (서버 집계) ==========

    private static final List<String> VALID_PAYMENT_CYCLES = List.of("월납", "6월납", "연납", "년납");
    private static final List<String> EXCLUDED_CONTRACT_STATUSES = List.of("C02", "C04", "C09", "C11");

    /**
     * 보험사별 실적순위 — 3개 테이블(보험사별/조직별/인별)을 한 번에 반환
     * 프론트 InsuranceRank.tsx의 useMemo 집계 로직을 서버로 이관
     */
    public List<Map<String, Object>> aggregateInsuranceRanking(
            String storeCode, String performanceMonth, String dataSource, String rankingType) {

        if (performanceMonth == null || performanceMonth.length() < 6) return Collections.emptyList();

        int year = Integer.parseInt(performanceMonth.substring(0, 4));
        int month = Integer.parseInt(performanceMonth.substring(4, 6));

        // 전월 계산
        int prevYear = month == 1 ? year - 1 : year;
        int prevMonth = month == 1 ? 12 : month - 1;
        String prevFrom = String.format("%04d%02d01", prevYear, prevMonth);
        String currentMonthFrom = performanceMonth + "01";

        java.time.YearMonth ym = java.time.YearMonth.of(year, month);
        String currentTo = performanceMonth + String.format("%02d", ym.lengthOfMonth());

        boolean bonsa = isBonsa(dataSource);

        // 계약 조회 (전월01~당월말, contractStatus=전체)
        String managementMode = "1";
        Pageable pageable = PageRequest.of(0, Integer.MAX_VALUE);
        ResponseContractMasterPage resp = contractService.searchContractsResponse(
                null, null, prevFrom, currentTo,
                null, null, null, null, null,
                null, null, null, storeCode, null, null,
                null, null, null, managementMode, null, false, pageable);

        List<Dto0_ContractMaster> allContracts = resp.getContent() != null ? resp.getContent() : Collections.emptyList();

        // 납입주기 필터
        allContracts = allContracts.stream()
                .filter(c -> c.getPaymentCycle() != null && VALID_PAYMENT_CYCLES.contains(c.getPaymentCycle()))
                .collect(Collectors.toList());

        // 당월/전월 분리
        List<Dto0_ContractMaster> currentContracts = new ArrayList<>();
        List<Dto0_ContractMaster> prevContracts = new ArrayList<>();
        for (Dto0_ContractMaster c : allContracts) {
            String cd = c.getContractDate();
            if (cd == null) continue;
            if (cd.compareTo(currentMonthFrom) >= 0) {
                // 당월: C01만
                if ("C01".equals(c.getContractStatus())) currentContracts.add(c);
            } else {
                // 전월: EXCLUDED 제외
                if (c.getContractStatus() != null && !EXCLUDED_CONTRACT_STATUSES.contains(c.getContractStatus())) {
                    prevContracts.add(c);
                }
            }
        }

        // === 1. 보험사별 집계 ===
        Map<String, long[]> isrCurrent = new LinkedHashMap<>(); // [count, monthlyP, firstP]
        Map<String, long[]> isrPrev = new LinkedHashMap<>();
        Map<String, Set<String>> isrCurrentPolicies = new LinkedHashMap<>();
        Map<String, Set<String>> isrPrevPolicies = new LinkedHashMap<>();

        for (Dto0_ContractMaster c : currentContracts) {
            String isr = c.getInsuranceCompanyCode();
            if (isr == null || isr.isEmpty()) continue;
            long monthlyP = calcMonthlyPremiumDto(c);
            long firstP = c.getOriginalPremium() != null ? c.getOriginalPremium() : 0;
            String policyKey = isr + "|" + (c.getPolicyNumber() != null ? c.getPolicyNumber() : "");

            isrCurrentPolicies.computeIfAbsent(isr, k -> new HashSet<>()).add(policyKey);
            long[] agg = isrCurrent.computeIfAbsent(isr, k -> new long[3]);
            agg[1] += monthlyP;
            agg[2] += firstP;
        }
        for (Map.Entry<String, Set<String>> e : isrCurrentPolicies.entrySet()) {
            isrCurrent.get(e.getKey())[0] = e.getValue().size();
        }

        for (Dto0_ContractMaster c : prevContracts) {
            String isr = c.getInsuranceCompanyCode();
            if (isr == null || isr.isEmpty()) continue;
            long monthlyP = calcMonthlyPremiumDto(c);
            long firstP = c.getOriginalPremium() != null ? c.getOriginalPremium() : 0;
            String policyKey = isr + "|" + (c.getPolicyNumber() != null ? c.getPolicyNumber() : "");

            isrPrevPolicies.computeIfAbsent(isr, k -> new HashSet<>()).add(policyKey);
            long[] agg = isrPrev.computeIfAbsent(isr, k -> new long[3]);
            agg[1] += monthlyP;
            agg[2] += firstP;
        }
        for (Map.Entry<String, Set<String>> e : isrPrevPolicies.entrySet()) {
            isrPrev.get(e.getKey())[0] = e.getValue().size();
        }

        // 보험사별 → 생보/손보 분류
        long lifeCurrentFirstP = 0, nonLifeCurrentFirstP = 0;
        for (Map.Entry<String, long[]> e : isrCurrent.entrySet()) {
            if (isLifeInsurance(e.getKey())) lifeCurrentFirstP += e.getValue()[2];
            else if (isNonLifeInsurance(e.getKey())) nonLifeCurrentFirstP += e.getValue()[2];
        }

        // 보험사별 행 생성
        List<Map<String, Object>> isrRows = new ArrayList<>();
        Set<String> allIsrCodes = new TreeSet<>(isrCurrent.keySet());
        allIsrCodes.addAll(isrPrev.keySet());
        for (String isr : allIsrCodes) {
            long[] cur = isrCurrent.getOrDefault(isr, new long[3]);
            long[] prev = isrPrev.getOrDefault(isr, new long[3]);
            String isrName = INSURANCE_COMPANY_NAME_MAP.getOrDefault(isr, isr);
            boolean isLife = isLifeInsurance(isr);
            long categoryTotal = isLife ? lifeCurrentFirstP : nonLifeCurrentFirstP;
            double shareRate = categoryTotal > 0 ? Math.floor((double) cur[2] / categoryTotal * 1000) / 10 : 0;

            Map<String, Object> row = new LinkedHashMap<>();
            row.put("insurerCode", isr);
            row.put("insurerName", isrName);
            row.put("category", isLife ? "생보" : "손보");
            row.put("currentCount", cur[0]);
            row.put("currentMonthlyPremium", cur[1]);
            row.put("currentFirstPremium", cur[2]);
            row.put("prevCount", prev[0]);
            row.put("prevMonthlyPremium", prev[1]);
            row.put("prevFirstPremium", prev[2]);
            row.put("diffCount", cur[0] - prev[0]);
            row.put("diffMonthlyPremium", cur[1] - prev[1]);
            row.put("diffFirstPremium", cur[2] - prev[2]);
            row.put("shareRate", shareRate);
            isrRows.add(row);
        }
        // 보험사별 정렬 (count 또는 firstPremium)
        boolean sortByCount = rankingType == null || rankingType.contains("건수");
        isrRows.sort(Comparator.comparing((Map<String, Object> r) -> (String) r.get("category"))
                .thenComparing(r -> sortByCount ? -((Number) r.get("currentCount")).longValue() : -((Number) r.get("currentFirstPremium")).longValue()));

        // 당월 계약을 생보/손보로 분리 (조직별/인별 순위에 사용)
        List<Dto0_ContractMaster> lifeCurrentContracts = currentContracts.stream()
                .filter(c -> isLifeInsurance(c.getInsuranceCompanyCode())).collect(Collectors.toList());
        List<Dto0_ContractMaster> nonLifeCurrentContracts = currentContracts.stream()
                .filter(c -> isNonLifeInsurance(c.getInsuranceCompanyCode())).collect(Collectors.toList());

        // === 2. 조직별 집계 (당월, 생보/손보 분리) ===
        List<Map<String, Object>> lifeOrgRows = buildOrgRankingRows(lifeCurrentContracts, bonsa);
        List<Map<String, Object>> nonLifeOrgRows = buildOrgRankingRows(nonLifeCurrentContracts, bonsa);

        // === 3. 인별 집계 (당월, 생보/손보 분리) ===
        List<Map<String, Object>> lifePersonRows = buildPersonRankingRows(lifeCurrentContracts, bonsa);
        List<Map<String, Object>> nonLifePersonRows = buildPersonRankingRows(nonLifeCurrentContracts, bonsa);

        // 복합 응답
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("_type", "insuranceRankingResult");
        result.put("insuranceRanking", isrRows);
        result.put("lifeOrgRanking", lifeOrgRows);
        result.put("nonLifeOrgRanking", nonLifeOrgRows);
        result.put("lifePersonRanking", lifePersonRows);
        result.put("nonLifePersonRanking", nonLifePersonRows);
        result.put("lifeCurrentFirstPremium", lifeCurrentFirstP);
        result.put("nonLifeCurrentFirstPremium", nonLifeCurrentFirstP);
        return List.of(result);
    }

    private List<Map<String, Object>> buildOrgRankingRows(List<Dto0_ContractMaster> contracts, boolean bonsa) {
        Map<String, long[]> orgAgg = new LinkedHashMap<>();
        Map<String, Set<String>> orgPolicies = new LinkedHashMap<>();
        long orgTotal = 0;
        for (Dto0_ContractMaster c : contracts) {
            String empCode = bonsa ? c.getCollectionEmployeeCode() : c.getRecruitEmployeeCode();
            if (empCode == null || empCode.isEmpty()) continue;
            SyClosingEmployeeMaster ce = closingDataCacheService.getEmployee(empCode);
            String orgName;
            if (ce != null) {
                orgName = ce.getHeadquartersName();
                if (orgName == null || orgName.isEmpty()) orgName = ce.getBusinessUnitName();
            } else {
                orgName = "(미분류)";
            }
            if (orgName == null || orgName.isEmpty()) orgName = "(미분류)";
            long monthlyP = calcMonthlyPremiumDto(c);
            long firstP = c.getOriginalPremium() != null ? c.getOriginalPremium() : 0;
            String policyKey = (c.getInsuranceCompanyCode() != null ? c.getInsuranceCompanyCode() : "") + "|" + (c.getPolicyNumber() != null ? c.getPolicyNumber() : "");
            orgPolicies.computeIfAbsent(orgName, k -> new HashSet<>()).add(policyKey);
            long[] agg = orgAgg.computeIfAbsent(orgName, k -> new long[3]);
            agg[1] += monthlyP;
            agg[2] += firstP;
            orgTotal += firstP;
        }
        for (Map.Entry<String, Set<String>> e : orgPolicies.entrySet()) {
            orgAgg.get(e.getKey())[0] = e.getValue().size();
        }
        List<Map<String, Object>> rows = new ArrayList<>();
        final long total = orgTotal;
        orgAgg.entrySet().stream()
                .sorted(Comparator.comparingLong((Map.Entry<String, long[]> e) -> e.getValue()[2]).reversed())
                .forEach(e -> {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("orgName", e.getKey());
                    row.put("count", e.getValue()[0]);
                    row.put("monthlyPremium", e.getValue()[1]);
                    row.put("firstPremium", e.getValue()[2]);
                    row.put("shareRate", total > 0 ? Math.floor((double) e.getValue()[2] / total * 1000) / 10 : 0);
                    rows.add(row);
                });
        return rows;
    }

    private List<Map<String, Object>> buildPersonRankingRows(List<Dto0_ContractMaster> contracts, boolean bonsa) {
        Map<String, long[]> personAgg = new LinkedHashMap<>();
        Map<String, Set<String>> personPolicies = new LinkedHashMap<>();
        Map<String, String> personNames = new LinkedHashMap<>();
        long personTotal = 0;
        for (Dto0_ContractMaster c : contracts) {
            String empCode = bonsa ? c.getCollectionEmployeeCode() : c.getRecruitEmployeeCode();
            if (empCode == null || empCode.isEmpty()) continue;
            String empName = bonsa ? c.getCollectionEmployeeName() : c.getRecruitEmployeeName();
            personNames.putIfAbsent(empCode, empName != null ? empName : empCode);
            long monthlyP = calcMonthlyPremiumDto(c);
            long firstP = c.getOriginalPremium() != null ? c.getOriginalPremium() : 0;
            String policyKey = (c.getInsuranceCompanyCode() != null ? c.getInsuranceCompanyCode() : "") + "|" + (c.getPolicyNumber() != null ? c.getPolicyNumber() : "");
            personPolicies.computeIfAbsent(empCode, k -> new HashSet<>()).add(policyKey);
            long[] agg = personAgg.computeIfAbsent(empCode, k -> new long[3]);
            agg[1] += monthlyP;
            agg[2] += firstP;
            personTotal += firstP;
        }
        for (Map.Entry<String, Set<String>> e : personPolicies.entrySet()) {
            personAgg.get(e.getKey())[0] = e.getValue().size();
        }
        List<Map<String, Object>> rows = new ArrayList<>();
        final long total = personTotal;
        personAgg.entrySet().stream()
                .sorted(Comparator.comparingLong((Map.Entry<String, long[]> e) -> e.getValue()[2]).reversed())
                .forEach(e -> {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("employeeCode", e.getKey());
                    row.put("employeeName", personNames.getOrDefault(e.getKey(), e.getKey()));
                    row.put("count", e.getValue()[0]);
                    row.put("monthlyPremium", e.getValue()[1]);
                    row.put("firstPremium", e.getValue()[2]);
                    row.put("shareRate", total > 0 ? Math.floor((double) e.getValue()[2] / total * 1000) / 10 : 0);
                    rows.add(row);
                });
        return rows;
    }

    // ========== 영업일보 (서버 집계) ==========

    /**
     * 영업일보 서버 집계 — 사원별 그룹핑 + 상품분류 + 조직 롤업
     * 프론트 DailyReport.tsx의 groupByEmployee + buildOrgRows 로직 이관
     */
    public List<Map<String, Object>> aggregateDailyReport(
            String storeCode, String contractDateFrom, String contractDateTo,
            String contractType, String insurerType, String insurerCode,
            String paymentMethod, String employeeCode, String dataSource) {

        boolean bonsa = isBonsa(dataSource);
        String managementMode = "1";

        // insurerType → insurerCode prefix 변환
        String resolvedInsurerCode = insurerCode;
        if ((resolvedInsurerCode == null || resolvedInsurerCode.isEmpty()) && insurerType != null) {
            if ("생보".equals(insurerType)) resolvedInsurerCode = "ISR1";
            else if ("손보".equals(insurerType)) resolvedInsurerCode = "ISR2";
        }

        // employeeCode → 본사DATA=수금사원, 사업단DATA=모집사원
        String recruitEmpCode = bonsa ? null : employeeCode;
        String collectionEmpCode = bonsa ? employeeCode : null;

        Pageable pageable = PageRequest.of(0, Integer.MAX_VALUE);
        ResponseContractMasterPage resp = contractService.searchContractsResponse(
                resolvedInsurerCode, null, contractDateFrom, contractDateTo,
                "C01", null, null, recruitEmpCode, collectionEmpCode,
                contractType, null, null, storeCode, null, null,
                paymentMethod, null, null, managementMode, null, false, pageable);

        List<Dto0_ContractMaster> contracts = resp.getContent() != null ? resp.getContent() : Collections.emptyList();

        // 사원별 그룹핑
        Map<String, DailyReportEmpAgg> empMap = new LinkedHashMap<>();
        for (Dto0_ContractMaster c : contracts) {
            String empCode2 = bonsa ? c.getCollectionEmployeeCode() : c.getRecruitEmployeeCode();
            if (empCode2 == null || empCode2.isEmpty()) continue;

            DailyReportEmpAgg emp = empMap.computeIfAbsent(empCode2, k -> {
                DailyReportEmpAgg a = new DailyReportEmpAgg();
                a.employeeCode = k;
                a.employeeName = bonsa ? c.getCollectionEmployeeName() : c.getRecruitEmployeeName();
                a.buName = c.getBusinessUnitName();
                a.hqName = c.getHeadquartersName();
                a.brName = c.getSubBranchName();
                a.ctName = c.getCenterName();
                a.tmName = c.getTeamName();
                return a;
            });

            long premium = c.getOriginalPremium() != null ? c.getOriginalPremium() : 0;
            long monthlyP = calcMonthlyPremiumDto(c);
            long converted = bonsa ? 0 : (c.getTotalConvertedPremium() != null ? c.getTotalConvertedPremium() : 0);

            emp.totalCount++;
            emp.totalPremium += premium;
            emp.totalMonthlyPremium += monthlyP;
            emp.totalConverted += converted;

            // 상품분류
            String category = classifyProduct(c);
            switch (category) {
                case "protection":
                    emp.protectionCount++; emp.protectionPremium += premium; emp.protectionMonthlyP += monthlyP; break;
                case "savings":
                    emp.savingsCount++; emp.savingsPremium += premium; emp.savingsMonthlyP += monthlyP; break;
                case "general":
                    emp.generalCount++; emp.generalPremium += premium; emp.generalMonthlyP += monthlyP; break;
                case "auto":
                    emp.autoCount++; emp.autoPremium += premium; emp.autoMonthlyP += monthlyP; break;
                case "etc":
                    emp.etcCount++; emp.etcPremium += premium; emp.etcMonthlyP += monthlyP; break;
                default: // longTerm
                    emp.longTermCount++; emp.longTermPremium += premium; emp.longTermMonthlyP += monthlyP; break;
            }
        }

        // FC 레벨 행 생성
        List<Map<String, Object>> rows = new ArrayList<>();
        for (DailyReportEmpAgg emp : empMap.values()) {
            rows.add(empAggToMap(emp));
        }

        rows.sort(Comparator.comparing((Map<String, Object> r) -> str(r, "buName"))
                .thenComparing(r -> str(r, "hqName"))
                .thenComparing(r -> str(r, "employeeName")));
        return rows;
    }

    /** 상품분류 — 프론트 classifyProduct() 이관 */
    private String classifyProduct(Dto0_ContractMaster c) {
        String productGroup = c.getProductGroup();
        String ct = c.getContractType();

        if (productGroup != null) {
            if (productGroup.contains("보장")) return "protection";
            if (productGroup.contains("저축") || productGroup.contains("변액")) return "savings";
        }
        if ("자동차".equals(ct)) return "auto";
        if ("일반".equals(ct)) return "general";
        return "longTerm";
    }

    /** 영업일보 사원별 집계 내부 클래스 */
    private static class DailyReportEmpAgg {
        String employeeCode, employeeName;
        String buName, hqName, brName, ctName, tmName;
        int totalCount; long totalPremium, totalMonthlyPremium, totalConverted;
        int protectionCount; long protectionPremium, protectionMonthlyP;
        int savingsCount; long savingsPremium, savingsMonthlyP;
        int longTermCount; long longTermPremium, longTermMonthlyP;
        int generalCount; long generalPremium, generalMonthlyP;
        int autoCount; long autoPremium, autoMonthlyP;
        int etcCount; long etcPremium, etcMonthlyP;
    }

    private Map<String, Object> empAggToMap(DailyReportEmpAgg e) {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("employeeCode", e.employeeCode);
        row.put("employeeName", e.employeeName);
        row.put("buName", e.buName);
        row.put("hqName", e.hqName);
        row.put("brName", e.brName);
        row.put("ctName", e.ctName);
        row.put("tmName", e.tmName);
        row.put("totalCount", e.totalCount);
        row.put("totalMonthlyPremium", e.totalMonthlyPremium);
        row.put("totalPremium", e.totalPremium);
        row.put("totalConverted", e.totalConverted);
        row.put("protectionCount", e.protectionCount);
        row.put("protectionMonthlyPremium", e.protectionMonthlyP);
        row.put("protectionPremium", e.protectionPremium);
        row.put("savingsCount", e.savingsCount);
        row.put("savingsMonthlyPremium", e.savingsMonthlyP);
        row.put("savingsPremium", e.savingsPremium);
        row.put("longTermCount", e.longTermCount);
        row.put("longTermMonthlyPremium", e.longTermMonthlyP);
        row.put("longTermPremium", e.longTermPremium);
        row.put("generalCount", e.generalCount);
        row.put("generalMonthlyPremium", e.generalMonthlyP);
        row.put("generalPremium", e.generalPremium);
        row.put("autoCount", e.autoCount);
        row.put("autoMonthlyPremium", e.autoMonthlyP);
        row.put("autoPremium", e.autoPremium);
        row.put("etcCount", e.etcCount);
        row.put("etcMonthlyPremium", e.etcMonthlyP);
        row.put("etcPremium", e.etcPremium);
        return row;
    }
}
