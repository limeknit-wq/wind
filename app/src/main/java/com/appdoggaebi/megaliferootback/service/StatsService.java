package com.appdoggaebi.megaliferootback.service;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionDetailEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployee;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionDetailEmployeeRepository;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionSummaryEmployeeRepository;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.appdoggaebi.megaliferootback.contract.repository.ContractMasterRepository;
import com.appdoggaebi.megaliferootback.domain.dto.*;
import com.appdoggaebi.megaliferootback.domain.response.*;
import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeRepository;
import com.appdoggaebi.megaliferootback.hr.repository.StoreMasterRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.temporal.ChronoUnit;
import java.util.*;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.function.Function;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class StatsService {

    private final ContractMasterRepository contractMasterRepository;
    private final EmployeeRepository employeeRepository;
    private final CommissionSummaryEmployeeRepository commissionSummaryEmployeeRepository;
    private final CommissionDetailEmployeeRepository commissionDetailEmployeeRepository;
    private final StoreMasterRepository storeMasterRepository;

    /**
     * 영업일보 (본사/사업단) - Daily sales report
     */
    public List<Map<String, Object>> getDailyReport(String org, String contractDateFrom, String contractDateTo,
                                                     String insuranceType, String insuranceCompanyCode,
                                                     String orgLevel) {
        log.debug("getDailyReport - org: {}, from: {}, to: {}, insuranceType: {}, companyCode: {}, orgLevel: {}",
                org, contractDateFrom, contractDateTo, insuranceType, insuranceCompanyCode, orgLevel);

        List<ContractMaster> contracts = contractMasterRepository.findByContractDateBetween(contractDateFrom, contractDateTo);

        if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) {
            contracts = contracts.stream()
                    .filter(c -> insuranceCompanyCode.equals(c.getInsuranceCompanyCode()))
                    .toList();
        }
        if (insuranceType != null && !insuranceType.isEmpty()) {
            contracts = contracts.stream()
                    .filter(c -> insuranceType.equals(c.getInsuranceTypeCode()))
                    .toList();
        }

        return contracts.stream()
                .collect(Collectors.groupingBy(
                        c -> c.getContractDate() != null ? c.getContractDate() : ""))
                .entrySet().stream()
                .sorted(Map.Entry.comparingByKey())
                .map(entry -> {
                    Map<String, Object> map = new HashMap<>();
                    map.put("reportDate", entry.getKey());
                    map.put("totalContracts", entry.getValue().size());
                    map.put("totalPremium", entry.getValue().stream()
                            .mapToLong(c -> c.getOriginalPremium() != null ? c.getOriginalPremium() : 0L)
                            .sum());
                    return map;
                })
                .toList();
    }

    /**
     * 보험사별 현황 - Insurance company status
     */
    public List<Map<String, Object>> getInsuranceStatus(String org, String contractDateFrom, String contractDateTo) {
        log.debug("getInsuranceStatus - org: {}, from: {}, to: {}", org, contractDateFrom, contractDateTo);

        List<ContractMaster> contracts = contractMasterRepository.findByContractDateBetween(contractDateFrom, contractDateTo);

        return contracts.stream()
                .collect(Collectors.groupingBy(
                        c -> c.getInsuranceCompanyCode() != null ? c.getInsuranceCompanyCode() : ""))
                .entrySet().stream()
                .map(entry -> {
                    Map<String, Object> map = new HashMap<>();
                    map.put("insuranceCompanyCode", entry.getKey());
                    map.put("insuranceCompanyName", entry.getKey());
                    map.put("contractCount", entry.getValue().size());
                    map.put("totalPremium", entry.getValue().stream()
                            .mapToLong(c -> c.getOriginalPremium() != null ? c.getOriginalPremium() : 0L)
                            .sum());
                    return map;
                })
                .sorted((a, b) -> Long.compare(
                        (Long) b.getOrDefault("totalPremium", 0L),
                        (Long) a.getOrDefault("totalPremium", 0L)))
                .toList();
    }

    /**
     * 부서별 순위 - Department ranking
     */
    public List<Map<String, Object>> getDeptRanking(String performanceMonth, String orgLevel) {
        log.debug("getDeptRanking - performanceMonth: {}, orgLevel: {}", performanceMonth, orgLevel);

        List<CommissionSummaryEmployee> summaries = commissionSummaryEmployeeRepository.findByPerformanceMonth(performanceMonth);

        Map<String, List<CommissionSummaryEmployee>> grouped = summaries.stream()
                .collect(Collectors.groupingBy(s -> {
                    if ("branch".equals(orgLevel) && s.getBranchCode() != null) return s.getBranchCode();
                    if ("subBranch".equals(orgLevel) && s.getSubBranchCode() != null) return s.getSubBranchCode();
                    return s.getHeadquartersCode() != null ? s.getHeadquartersCode() : "";
                }));

        AtomicInteger rankCounter = new AtomicInteger(1);
        return grouped.entrySet().stream()
                .map(entry -> {
                    Map<String, Object> map = new HashMap<>();
                    map.put("deptCode", entry.getKey());
                    map.put("deptName", entry.getKey());
                    map.put("contractCount", entry.getValue().stream()
                            .mapToInt(s -> s.getNewContractCount() != null ? s.getNewContractCount() : 0)
                            .sum());
                    map.put("totalPremium", entry.getValue().stream()
                            .mapToLong(s -> s.getPaidCommission() != null ? s.getPaidCommission() : 0L)
                            .sum());
                    return map;
                })
                .sorted((a, b) -> Long.compare(
                        (Long) b.getOrDefault("totalPremium", 0L),
                        (Long) a.getOrDefault("totalPremium", 0L)))
                .map(map -> {
                    map.put("rank", rankCounter.getAndIncrement());
                    return map;
                })
                .toList();
    }

    /**
     * 보험사별 순위 - Insurance company ranking
     */
    public List<Map<String, Object>> getInsuranceRanking(String performanceMonth) {
        log.debug("getInsuranceRanking - performanceMonth: {}", performanceMonth);

        List<CommissionSummaryEmployee> summaries = commissionSummaryEmployeeRepository.findByPerformanceMonth(performanceMonth);

        AtomicInteger rankCounter = new AtomicInteger(1);
        return summaries.stream()
                .collect(Collectors.groupingBy(s -> s.getHeadquartersCode() != null ? s.getHeadquartersCode() : ""))
                .entrySet().stream()
                .map(entry -> {
                    Map<String, Object> map = new HashMap<>();
                    map.put("insuranceCompanyCode", entry.getKey());
                    map.put("insuranceCompanyName", entry.getKey());
                    map.put("contractCount", entry.getValue().stream()
                            .mapToInt(s -> s.getNewContractCount() != null ? s.getNewContractCount() : 0)
                            .sum());
                    map.put("totalPremium", entry.getValue().stream()
                            .mapToLong(s -> s.getPaidCommission() != null ? s.getPaidCommission() : 0L)
                            .sum());
                    return map;
                })
                .sorted((a, b) -> Long.compare(
                        (Long) b.getOrDefault("totalPremium", 0L),
                        (Long) a.getOrDefault("totalPremium", 0L)))
                .map(map -> {
                    map.put("rank", rankCounter.getAndIncrement());
                    return map;
                })
                .toList();
    }

    /**
     * 월별 실적 - Monthly performance
     */
    public List<Map<String, Object>> getMonthlyPerformance(String org, String performanceMonthFrom,
                                                            String performanceMonthTo) {
        log.debug("getMonthlyPerformance - org: {}, from: {}, to: {}", org, performanceMonthFrom, performanceMonthTo);

        List<ContractMaster> contracts = contractMasterRepository.findByContractDateBetween(
                performanceMonthFrom + "01", performanceMonthTo + "31");

        return contracts.stream()
                .collect(Collectors.groupingBy(c -> {
                    String date = c.getContractDate();
                    return (date != null && date.length() >= 6) ? date.substring(0, 6) : "";
                }))
                .entrySet().stream()
                .sorted(Map.Entry.comparingByKey())
                .map(entry -> {
                    Map<String, Object> map = new HashMap<>();
                    map.put("performanceMonth", entry.getKey());
                    map.put("contractCount", entry.getValue().size());
                    map.put("totalPremium", entry.getValue().stream()
                            .mapToLong(c -> c.getOriginalPremium() != null ? c.getOriginalPremium() : 0L)
                            .sum());
                    map.put("conversionPremium", entry.getValue().stream()
                            .mapToLong(c -> c.getMonthlyConvertedPremium() != null ? c.getMonthlyConvertedPremium() : 0L)
                            .sum());
                    return map;
                })
                .toList();
    }

    /**
     * 실적 요약 - Performance summary
     */
    public Map<String, Object> getPerformanceSummary(String org, String performanceMonth) {
        log.debug("getPerformanceSummary - org: {}, performanceMonth: {}", org, performanceMonth);

        List<CommissionSummaryEmployee> summaries = commissionSummaryEmployeeRepository.findByPerformanceMonth(performanceMonth);

        int totalContracts = summaries.stream()
                .mapToInt(s -> s.getNewContractCount() != null ? s.getNewContractCount() : 0)
                .sum();
        long totalPremium = summaries.stream()
                .mapToLong(s -> s.getPaidCommission() != null ? s.getPaidCommission() : 0L)
                .sum();
        long monthlyAvg = summaries.isEmpty() ? 0L : totalPremium / Math.max(summaries.size(), 1);

        Map<String, Object> result = new HashMap<>();
        result.put("totalContractCount", totalContracts);
        result.put("totalPremium", totalPremium);
        result.put("monthlyAvgPremium", monthlyAvg);
        return result;
    }

    // ========== 마감현황 영업일보 ==========

    /** 날짜 문자열(yyyy-MM-dd 또는 yyyyMMdd)을 업적년월(yyyyMM)로 변환 */
    private String toPerformanceMonth(String dateStr) {
        if (dateStr == null || dateStr.isEmpty()) return null;
        String cleaned = dateStr.replace("-", "");
        return cleaned.length() >= 6 ? cleaned.substring(0, 6) : null;
    }

    /** 위촉일자 기준 환산월수 계산 */
    private Double calcConvertedMonths(String commissionDate) {
        if (commissionDate == null || commissionDate.isEmpty()) return null;
        try {
            String cleaned = commissionDate.replace("-", "");
            if (cleaned.length() < 8) return null;
            LocalDate date = LocalDate.parse(cleaned, DateTimeFormatter.ofPattern("yyyyMMdd"));
            long months = ChronoUnit.MONTHS.between(date, LocalDate.now());
            return (double) months;
        } catch (Exception e) {
            return null;
        }
    }

    /** 조직계층 정보 (StoreMaster 트리 기반) */
    private static class OrgInfo {
        String businessUnit;   // 사업단 (depth 1)
        String headquarters;   // 본부 (depth 2)
        String branch;         // 지점 (depth 3)
        String center;         // 센터(팀) (depth 4)
        String team;           // 팀 (depth 5)
    }

    /**
     * StoreMaster 트리를 순회하여 storeCode → OrgInfo 매핑을 빌드한다.
     * 루트(메가(주))의 직계 자식이 depth 1 (사업단), 그 자식이 depth 2 (본부), ...
     */
    private Map<String, OrgInfo> buildStoreOrgMap() {
        List<StoreMaster> allStores = storeMasterRepository.findAll();
        Map<String, StoreMaster> storeMap = new HashMap<>();
        for (StoreMaster s : allStores) {
            if (s.getStoreCode() != null) storeMap.put(s.getStoreCode(), s);
        }

        // 루트 찾기: directStoreCode가 자기 자신이거나 map에 없는 노드
        String rootCode = null;
        for (StoreMaster s : allStores) {
            if (s.getStoreCode() == null || s.getDirectStoreCode() == null) continue;
            if (s.getDirectStoreCode().equals(s.getStoreCode()) ||
                !storeMap.containsKey(s.getDirectStoreCode())) {
                rootCode = s.getStoreCode();
                break;
            }
        }

        Map<String, OrgInfo> result = new HashMap<>();
        final String finalRoot = rootCode;

        for (StoreMaster s : allStores) {
            if (s.getStoreCode() == null) continue;

            // 루트까지의 조상 체인 수집: [self, parent, grandparent, ..., child_of_root]
            List<StoreMaster> chain = new ArrayList<>();
            String current = s.getStoreCode();
            Set<String> visited = new HashSet<>();
            while (current != null && !current.equals(finalRoot) && visited.add(current)) {
                StoreMaster sm = storeMap.get(current);
                if (sm == null) break;
                chain.add(sm);
                current = sm.getDirectStoreCode();
            }

            // chain을 뒤집으면 [level1(사업단), level2(본부), ..., self]
            Collections.reverse(chain);

            OrgInfo info = new OrgInfo();
            if (chain.size() > 0) info.businessUnit = chain.get(0).getStoreName();
            if (chain.size() > 1) info.headquarters = chain.get(1).getStoreName();
            if (chain.size() > 2) info.branch = chain.get(2).getStoreName();
            if (chain.size() > 3) info.center = chain.get(3).getStoreName();
            if (chain.size() > 4) info.team = chain.get(4).getStoreName();

            result.put(s.getStoreCode(), info);
        }

        return result;
    }

    /** 대량 IN 절 배치 조회 (MSSQL 2100 파라미터 제한 대응) */
    private Map<String, ContractMaster> batchFetchContracts(Set<String> policyNos) {
        Map<String, ContractMaster> result = new HashMap<>();
        if (policyNos == null || policyNos.isEmpty()) return result;
        List<String> pnList = new ArrayList<>(policyNos);
        int batchSize = 1000;
        for (int i = 0; i < pnList.size(); i += batchSize) {
            List<String> chunk = pnList.subList(i, Math.min(i + batchSize, pnList.size()));
            List<ContractMaster> contracts = contractMasterRepository.findByPolicyNumberIn(chunk);
            for (ContractMaster cm : contracts) {
                result.putIfAbsent(cm.getPolicyNumber(), cm);
            }
        }
        return result;
    }

    /** 대량 사원 배치 조회 */
    private Map<String, Employee> batchFetchEmployees(Set<String> empCodes) {
        Map<String, Employee> result = new HashMap<>();
        if (empCodes == null || empCodes.isEmpty()) return result;
        List<String> codeList = new ArrayList<>(empCodes);
        int batchSize = 1000;
        for (int i = 0; i < codeList.size(); i += batchSize) {
            List<String> chunk = codeList.subList(i, Math.min(i + batchSize, codeList.size()));
            List<Employee> employees = employeeRepository.findByEmployeeCodeIn(chunk);
            for (Employee e : employees) {
                result.putIfAbsent(e.getEmployeeCode(), e);
            }
        }
        return result;
    }

    /** 상품군(productGroup)이 보장성인지 여부 */
    private boolean isProtection(ContractMaster cm) {
        if (cm == null || cm.getProductGroup() == null) return false;
        return cm.getProductGroup().contains("보장");
    }

    /** 상품군(productGroup)이 저축성인지 여부 */
    private boolean isSavings(ContractMaster cm) {
        if (cm == null || cm.getProductGroup() == null) return false;
        return cm.getProductGroup().contains("저축");
    }

    /** 계약구분(contractType)이 장기인지 여부 */
    private boolean isLongTerm(ContractMaster cm) {
        if (cm == null || cm.getContractType() == null) return false;
        return cm.getContractType().contains("장기");
    }

    /** 계약구분(contractType)이 일반인지 여부 */
    private boolean isGeneral(ContractMaster cm) {
        if (cm == null || cm.getContractType() == null) return false;
        return cm.getContractType().contains("일반");
    }

    /** 계약구분이 장기도 일반도 아닌 기타인지 여부 */
    private boolean isEtc(ContractMaster cm) {
        return !isLongTerm(cm) && !isGeneral(cm);
    }

    /**
     * 영업일보(인별) - By Person
     * DISTINCT 증권번호 → ContractMaster.collectionEmployeeCode 기준 사원 귀속
     * 886K → ~20K 증권 (중복 제거)
     */
    public List<DtoDailyReportByPerson> getDailyReportByPerson(String org,
                                                                String contractDateFrom, String contractDateTo,
                                                                String paymentMethod, String orgLevel,
                                                                String contractType, String insurerType,
                                                                String insurerCode, String employeeName,
                                                                String includeSubOrg) {
        log.debug("getDailyReportByPerson - org: {}, from: {}, to: {}, paymentMethod: {}, orgLevel: {}, " +
                "contractType: {}, insurerType: {}, insurerCode: {}, employeeName: {}, includeSubOrg: {}",
                org, contractDateFrom, contractDateTo, paymentMethod, orgLevel,
                contractType, insurerType, insurerCode, employeeName, includeSubOrg);

        // 1. 날짜 → 업적년월 변환
        String perfMonth = toPerformanceMonth(contractDateFrom);
        if (perfMonth == null) return List.of();

        // 2. DISTINCT 증권번호 조회 → ~20K
        List<String> distinctPolicyNos = commissionDetailEmployeeRepository
                .findDistinctPolicyNumbersByPerformanceMonth(perfMonth);
        if (distinctPolicyNos.isEmpty()) return List.of();
        log.info("DISTINCT policyNumbers for {}: {}", perfMonth, distinctPolicyNos.size());

        // 3. 계약마스터 배치 조회
        Set<String> policyNoSet = new HashSet<>(distinctPolicyNos);
        Map<String, ContractMaster> contractMap = batchFetchContracts(policyNoSet);

        // 4. ContractMaster.collectionEmployeeCode(수금사원) 기준으로 사원 귀속
        //    수금사원코드가 없으면 모집사원코드(recruitEmployeeCode) fallback
        Map<String, Set<String>> empToPolicies = new LinkedHashMap<>();
        for (String policyNo : distinctPolicyNos) {
            ContractMaster cm = contractMap.get(policyNo != null ? policyNo.trim() : policyNo);
            String empCode = null;
            if (cm != null) {
                empCode = cm.getCollectionEmployeeCode();
                if (empCode == null || empCode.trim().isEmpty()) {
                    empCode = cm.getRecruitEmployeeCode();
                }
            }
            if (empCode == null || empCode.trim().isEmpty()) continue;
            empCode = empCode.trim();
            empToPolicies.computeIfAbsent(empCode, k -> new HashSet<>()).add(policyNo.trim());
        }

        // 5. 사원마스터 배치 조회
        Map<String, Employee> empMap = batchFetchEmployees(empToPolicies.keySet());

        // 6. StoreMaster 트리로 조직계층 매핑
        Map<String, OrgInfo> storeOrgMap = buildStoreOrgMap();

        // 7. 증권 레벨 필터 (ContractMaster 기반)
        for (Set<String> policies : empToPolicies.values()) {
            policies.removeIf(policyNo -> {
                ContractMaster cm = contractMap.get(policyNo);
                if (paymentMethod != null && !paymentMethod.isEmpty()) {
                    if (cm == null || !paymentMethod.equals(cm.getPaymentCycle())) return true;
                }
                if (contractType != null && !contractType.isEmpty()) {
                    if (cm == null || !contractType.equals(cm.getContractType())) return true;
                }
                if (insurerType != null && !insurerType.isEmpty()) {
                    if (cm == null) return true;
                    String typeCode = cm.getInsuranceTypeCode();
                    if ("생보".equals(insurerType) && (typeCode == null || !typeCode.contains("생"))) return true;
                    if ("손보".equals(insurerType) && (typeCode == null || !typeCode.contains("손"))) return true;
                }
                if (insurerCode != null && !insurerCode.isEmpty()) {
                    if (cm == null || !insurerCode.equals(cm.getInsuranceCompanyCode())) return true;
                }
                return false;
            });
        }
        empToPolicies.entrySet().removeIf(entry -> entry.getValue().isEmpty());

        // 8. 사원명 필터
        if (employeeName != null && !employeeName.isEmpty()) {
            empToPolicies.entrySet().removeIf(entry -> {
                Employee emp = empMap.get(entry.getKey());
                return emp == null || emp.getEmployeeName() == null || !emp.getEmployeeName().contains(employeeName);
            });
        }

        // 9. 사원별 DTO 빌드
        List<DtoDailyReportByPerson> result = new ArrayList<>();
        for (Map.Entry<String, Set<String>> entry : empToPolicies.entrySet()) {
            String empCode = entry.getKey();
            Set<String> policies = entry.getValue();
            Employee emp = empMap.get(empCode);

            DtoDailyReportByPerson dto = new DtoDailyReportByPerson();

            String storeCode = emp != null ? emp.getStoreCode() : null;
            OrgInfo orgInfo = storeCode != null ? storeOrgMap.get(storeCode) : null;
            dto.setBusinessUnit(orgInfo != null ? orgInfo.businessUnit : null);
            dto.setHeadquarters(orgInfo != null ? orgInfo.headquarters : null);
            dto.setBranch(orgInfo != null ? orgInfo.branch : null);
            dto.setCenter(orgInfo != null ? orgInfo.center : null);
            dto.setTeam(orgInfo != null ? orgInfo.team : null);
            dto.setEmployeeName(emp != null ? emp.getEmployeeName() : null);

            int totalCount = 0, protCount = 0, savCount = 0, ltCount = 0, genCount = 0, etcCount = 0;
            long totalPremium = 0, totalMonthlyP = 0, totalConverted = 0, totalAdjusted = 0;
            long protMonthlyP = 0, protPremium = 0, savMonthlyP = 0, savPremium = 0;
            long ltMonthlyP = 0, ltPremium = 0, genMonthlyP = 0, genPremium = 0;
            long etcMonthlyP = 0, etcPremium = 0;

            for (String policyNo : policies) {
                ContractMaster cm = contractMap.get(policyNo);
                long premium = (cm != null && cm.getOriginalPremium() != null) ? cm.getOriginalPremium() : 0L;
                long monthlyP = (cm != null && cm.getMonthlyConvertedPremium() != null) ? cm.getMonthlyConvertedPremium() : 0L;
                long converted = (cm != null && cm.getTotalConvertedPremium() != null) ? cm.getTotalConvertedPremium() : 0L;
                double rate = (cm != null && cm.getAdjustmentRate() != null) ? cm.getAdjustmentRate() : 1.0;
                long adjusted = (long) (converted * rate);

                totalCount++;
                totalPremium += premium;
                totalMonthlyP += monthlyP;
                totalConverted += converted;
                totalAdjusted += adjusted;

                if (isProtection(cm)) { protCount++; protMonthlyP += monthlyP; protPremium += premium; }
                if (isSavings(cm))    { savCount++;  savMonthlyP += monthlyP;  savPremium += premium; }
                if (isLongTerm(cm))   { ltCount++;   ltMonthlyP += monthlyP;   ltPremium += premium; }
                if (isGeneral(cm))    { genCount++;  genMonthlyP += monthlyP;  genPremium += premium; }
                if (isEtc(cm))        { etcCount++;  etcMonthlyP += monthlyP;  etcPremium += premium; }
            }

            dto.setTotalCount(totalCount);
            dto.setTotalMonthlyPremium(totalMonthlyP);
            dto.setTotalPremium(totalPremium);
            dto.setTotalConverted(totalConverted);
            dto.setTotalAdjusted(totalAdjusted);

            dto.setProtectionCount(protCount);
            dto.setProtectionMonthlyPremium(protMonthlyP);
            dto.setProtectionPremium(protPremium);

            dto.setSavingsCount(savCount);
            dto.setSavingsMonthlyPremium(savMonthlyP);
            dto.setSavingsPremium(savPremium);

            dto.setLongTermCount(ltCount);
            dto.setLongTermMonthlyPremium(ltMonthlyP);
            dto.setLongTermPremium(ltPremium);

            dto.setGeneralCount(genCount);
            dto.setGeneralMonthlyPremium(genMonthlyP);
            dto.setGeneralPremium(genPremium);

            dto.setEtcCount(etcCount);
            dto.setEtcMonthlyPremium(etcMonthlyP);
            dto.setEtcPremium(etcPremium);

            result.add(dto);
        }

        return result.stream()
                .sorted(Comparator.comparing(DtoDailyReportByPerson::getBusinessUnit,
                        Comparator.nullsLast(Comparator.naturalOrder())))
                .collect(Collectors.toList());
    }

    /**
     * 영업일보(조직) - By Organization
     * getDailyReportByPerson 결과를 orgLevel 기준 집계
     */
    public List<DtoDailyReportByOrg> getDailyReportByOrg(String org,
                                                          String contractDateFrom, String contractDateTo,
                                                          String paymentMethod, String orgLevel,
                                                          String contractType, String insurerType,
                                                          String insurerCode, String employeeName,
                                                          String includeSubOrg) {
        log.debug("getDailyReportByOrg - org: {}, from: {}, to: {}, orgLevel: {}",
                org, contractDateFrom, contractDateTo, orgLevel);

        // 인별 데이터 조회 후 조직별 집계
        List<DtoDailyReportByPerson> personData = getDailyReportByPerson(
                org, contractDateFrom, contractDateTo, paymentMethod, orgLevel,
                contractType, insurerType, insurerCode, employeeName, includeSubOrg);

        // orgLevel에 따른 그룹핑 키 결정
        Function<DtoDailyReportByPerson, String> groupKeyFn;
        if ("본부".equals(orgLevel)) {
            groupKeyFn = p -> p.getHeadquarters() != null ? p.getHeadquarters() : "";
        } else if ("지점".equals(orgLevel)) {
            groupKeyFn = p -> p.getBranch() != null ? p.getBranch() : "";
        } else if ("센터".equals(orgLevel)) {
            groupKeyFn = p -> p.getCenter() != null ? p.getCenter() : "";
        } else if ("팀".equals(orgLevel)) {
            groupKeyFn = p -> p.getTeam() != null ? p.getTeam() : "";
        } else {
            // 기본: 사업단
            groupKeyFn = p -> p.getBusinessUnit() != null ? p.getBusinessUnit() : "";
        }

        Map<String, List<DtoDailyReportByPerson>> grouped = personData.stream()
                .collect(Collectors.groupingBy(groupKeyFn));

        List<DtoDailyReportByOrg> orgList = grouped.entrySet().stream()
                .map(entry -> {
                    DtoDailyReportByOrg dto = new DtoDailyReportByOrg();
                    List<DtoDailyReportByPerson> members = entry.getValue();
                    DtoDailyReportByPerson first = members.get(0);

                    // 조직 계층
                    dto.setBusinessUnit(first.getBusinessUnit());
                    dto.setHeadquarters(first.getHeadquarters());
                    dto.setBranch(first.getBranch());
                    dto.setCenter(first.getCenter());
                    dto.setTeam(first.getTeam());
                    dto.setHeadCount(members.size());

                    aggregateOrgDto(dto, members);
                    return dto;
                })
                .sorted(Comparator.comparing(DtoDailyReportByOrg::getBusinessUnit,
                        Comparator.nullsLast(Comparator.naturalOrder())))
                .collect(Collectors.toList());

        // <회사전체> 합계 행 추가 (맨 앞)
        if (!orgList.isEmpty()) {
            DtoDailyReportByOrg totalRow = new DtoDailyReportByOrg();
            totalRow.setBusinessUnit("<회사전체>");
            totalRow.setHeadCount(personData.size());
            aggregateOrgDto(totalRow, personData);
            orgList.add(0, totalRow);
        }

        return orgList;
    }

    /** 인별 데이터 리스트를 조직 DTO에 집계 */
    private void aggregateOrgDto(DtoDailyReportByOrg dto, List<DtoDailyReportByPerson> members) {
        // 전체 합산
        dto.setTotalCount(members.stream()
                .mapToInt(p -> p.getTotalCount() != null ? p.getTotalCount() : 0).sum());
        dto.setTotalMonthlyPremium(members.stream()
                .mapToLong(p -> p.getTotalMonthlyPremium() != null ? p.getTotalMonthlyPremium() : 0L).sum());
        dto.setTotalPremium(members.stream()
                .mapToLong(p -> p.getTotalPremium() != null ? p.getTotalPremium() : 0L).sum());
        dto.setTotalConverted(members.stream()
                .mapToLong(p -> p.getTotalConverted() != null ? p.getTotalConverted() : 0L).sum());
        dto.setTotalAdjusted(members.stream()
                .mapToLong(p -> p.getTotalAdjusted() != null ? p.getTotalAdjusted() : 0L).sum());

        // 보장 합산
        dto.setProtectionCount(members.stream()
                .mapToInt(p -> p.getProtectionCount() != null ? p.getProtectionCount() : 0).sum());
        dto.setProtectionMonthlyPremium(members.stream()
                .mapToLong(p -> p.getProtectionMonthlyPremium() != null ? p.getProtectionMonthlyPremium() : 0L).sum());
        dto.setProtectionPremium(members.stream()
                .mapToLong(p -> p.getProtectionPremium() != null ? p.getProtectionPremium() : 0L).sum());

        // 저축 합산
        dto.setSavingsCount(members.stream()
                .mapToInt(p -> p.getSavingsCount() != null ? p.getSavingsCount() : 0).sum());
        dto.setSavingsMonthlyPremium(members.stream()
                .mapToLong(p -> p.getSavingsMonthlyPremium() != null ? p.getSavingsMonthlyPremium() : 0L).sum());
        dto.setSavingsPremium(members.stream()
                .mapToLong(p -> p.getSavingsPremium() != null ? p.getSavingsPremium() : 0L).sum());

        // 장기 합산
        dto.setLongTermCount(members.stream()
                .mapToInt(p -> p.getLongTermCount() != null ? p.getLongTermCount() : 0).sum());
        dto.setLongTermMonthlyPremium(members.stream()
                .mapToLong(p -> p.getLongTermMonthlyPremium() != null ? p.getLongTermMonthlyPremium() : 0L).sum());
        dto.setLongTermPremium(members.stream()
                .mapToLong(p -> p.getLongTermPremium() != null ? p.getLongTermPremium() : 0L).sum());

        // 일반 합산
        dto.setGeneralCount(members.stream()
                .mapToInt(p -> p.getGeneralCount() != null ? p.getGeneralCount() : 0).sum());
        dto.setGeneralMonthlyPremium(members.stream()
                .mapToLong(p -> p.getGeneralMonthlyPremium() != null ? p.getGeneralMonthlyPremium() : 0L).sum());
        dto.setGeneralPremium(members.stream()
                .mapToLong(p -> p.getGeneralPremium() != null ? p.getGeneralPremium() : 0L).sum());

        // 기타 합산
        dto.setEtcCount(members.stream()
                .mapToInt(p -> p.getEtcCount() != null ? p.getEtcCount() : 0).sum());
        dto.setEtcMonthlyPremium(members.stream()
                .mapToLong(p -> p.getEtcMonthlyPremium() != null ? p.getEtcMonthlyPremium() : 0L).sum());
        dto.setEtcPremium(members.stream()
                .mapToLong(p -> p.getEtcPremium() != null ? p.getEtcPremium() : 0L).sum());
    }

    /**
     * 영업일보 상세 - Detail (lower table)
     * CommissionDetailEmployee + Employee + ContractMaster 조인
     */
    public List<DtoDailyReportDetail> getDailyReportDetail(String org,
                                                            String contractDateFrom, String contractDateTo,
                                                            String paymentMethod, String contractType,
                                                            String insurerType, String insurerCode,
                                                            String employeeName, String includeSubOrg) {
        log.debug("getDailyReportDetail - org: {}, from: {}, to: {}, paymentMethod: {}, contractType: {}",
                org, contractDateFrom, contractDateTo, paymentMethod, contractType);

        // 1. 업적년월 변환
        String perfMonth = toPerformanceMonth(contractDateFrom);
        if (perfMonth == null) return List.of();

        // 2. 수수료상세_사원 조회
        List<CommissionDetailEmployee> details = commissionDetailEmployeeRepository.findByPerformanceMonth(perfMonth);

        // 3. 사원마스터 배치 조회
        Set<String> empCodes = details.stream()
                .map(CommissionDetailEmployee::getEmployeeCode)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        Set<String> collEmpCodes = details.stream()
                .map(CommissionDetailEmployee::getCollectionEmployeeCode)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        Set<String> allEmpCodes = new HashSet<>(empCodes);
        allEmpCodes.addAll(collEmpCodes);
        Map<String, Employee> empMap = batchFetchEmployees(allEmpCodes);

        // 4. 계약마스터 배치 조회 (만기일자, 월납환산P, 조정율)
        Set<String> policyNos = details.stream()
                .map(CommissionDetailEmployee::getPolicyNumber)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        Map<String, ContractMaster> contractMap = batchFetchContracts(policyNos);

        // 사원명 필터
        if (employeeName != null && !employeeName.isEmpty()) {
            details = details.stream().filter(d -> {
                Employee emp = empMap.get(d.getEmployeeCode());
                return emp != null && emp.getEmployeeName() != null && emp.getEmployeeName().contains(employeeName);
            }).toList();
        }

        // 납입방법 필터
        if (paymentMethod != null && !paymentMethod.isEmpty()) {
            details = details.stream().filter(d -> {
                ContractMaster cm = contractMap.get(d.getPolicyNumber());
                return cm != null && paymentMethod.equals(cm.getPaymentCycle());
            }).toList();
        }

        // 계약구분 필터
        if (contractType != null && !contractType.isEmpty()) {
            details = details.stream().filter(d -> {
                ContractMaster cm = contractMap.get(d.getPolicyNumber());
                return cm != null && contractType.equals(cm.getContractType());
            }).toList();
        }

        // 보험사 유형 필터
        if (insurerType != null && !insurerType.isEmpty()) {
            details = details.stream().filter(d -> {
                ContractMaster cm = contractMap.get(d.getPolicyNumber());
                if (cm == null) return false;
                String typeCode = cm.getInsuranceTypeCode();
                if ("생보".equals(insurerType)) return typeCode != null && typeCode.contains("생");
                if ("손보".equals(insurerType)) return typeCode != null && typeCode.contains("손");
                return true;
            }).toList();
        }

        // 보험사 코드 필터
        if (insurerCode != null && !insurerCode.isEmpty()) {
            details = details.stream().filter(d -> {
                ContractMaster cm = contractMap.get(d.getPolicyNumber());
                return cm != null && insurerCode.equals(cm.getInsuranceCompanyCode());
            }).toList();
        }

        // 5. DTO 변환
        return details.stream()
                .map(d -> {
                    DtoDailyReportDetail dto = new DtoDailyReportDetail();
                    Employee emp = empMap.get(d.getEmployeeCode());
                    Employee collEmp = empMap.get(d.getCollectionEmployeeCode());
                    ContractMaster cm = contractMap.get(d.getPolicyNumber());

                    dto.setPolicyNo(d.getPolicyNumber());
                    dto.setCollectorName(collEmp != null ? collEmp.getEmployeeName()
                            : (emp != null ? emp.getEmployeeName() : null));
                    dto.setInsurerName(d.getPartnerCompany());
                    dto.setProductName(d.getProductName());
                    dto.setProductType(cm != null ? cm.getInsuranceTypeCode() : null);
                    dto.setMonthlyPremium(cm != null ? cm.getMonthlyConvertedPremium() : null);
                    dto.setPaidPremium(d.getPaidPremium());
                    dto.setConvertedPremium(d.getConvertedPremium());

                    // 조정환산액 = 환산보험료 × 조정율
                    long converted = d.getConvertedPremium() != null ? d.getConvertedPremium() : 0L;
                    double rate = (cm != null && cm.getAdjustmentRate() != null) ? cm.getAdjustmentRate() : 1.0;
                    dto.setAdjustedConverted((long) (converted * rate));

                    dto.setPaymentMethod(d.getPaymentMethod());
                    dto.setContractDate(d.getContractDate());
                    dto.setExpiryDate(cm != null ? cm.getMaturityDate() : null);
                    dto.setContractStatus(d.getContractStatus());
                    dto.setContractor(d.getContractor());
                    dto.setDivision(emp != null ? emp.getBusinessUnitCode() : null);
                    dto.setHeadquarters(emp != null ? emp.getHeadquartersCode() : null);

                    return dto;
                })
                .collect(Collectors.toList());
    }

    // ========== Response Methods ==========

    /**
     * 영업일보 (본사/사업단) - Response
     */
    public ResponseDailyReportPage getDailyReportResponse(String org, String contractDateFrom, String contractDateTo,
                                                          String insuranceType, String insuranceCompanyCode,
                                                          String orgLevel) {
        ResponseDailyReportPage response = new ResponseDailyReportPage();
        try {
            List<Map<String, Object>> reports = getDailyReport(org, contractDateFrom, contractDateTo,
                    insuranceType, insuranceCompanyCode, orgLevel);
            List<DtoDailyReport> dtoList = reports.stream()
                    .map(map -> {
                        DtoDailyReport dto = new DtoDailyReport();
                        dto.setReportDate((String) map.getOrDefault("reportDate", null));
                        dto.setTotalContracts((Integer) map.getOrDefault("totalContracts", null));
                        dto.setTotalPremium((Long) map.getOrDefault("totalPremium", null));
                        return dto;
                    })
                    .toList();
            response.setResult(true);
            response.setMessage("영업일보 조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("영업일보 조회 실패", e);
            response.setResult(false);
            response.setMessage("영업일보 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    /**
     * 보험사별 현황 - Response
     */
    public ResponseInsuranceStatusPage getInsuranceStatusResponse(String org, String contractDateFrom,
                                                                  String contractDateTo) {
        ResponseInsuranceStatusPage response = new ResponseInsuranceStatusPage();
        try {
            List<Map<String, Object>> statuses = getInsuranceStatus(org, contractDateFrom, contractDateTo);
            List<DtoInsuranceStatus> dtoList = statuses.stream()
                    .map(map -> {
                        DtoInsuranceStatus dto = new DtoInsuranceStatus();
                        dto.setInsuranceCompanyCode((String) map.getOrDefault("insuranceCompanyCode", null));
                        dto.setInsuranceCompanyName((String) map.getOrDefault("insuranceCompanyName", null));
                        dto.setContractCount((Integer) map.getOrDefault("contractCount", null));
                        dto.setTotalPremium((Long) map.getOrDefault("totalPremium", null));
                        return dto;
                    })
                    .toList();
            response.setResult(true);
            response.setMessage("보험사별 현황 조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("보험사별 현황 조회 실패", e);
            response.setResult(false);
            response.setMessage("보험사별 현황 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    /**
     * 부서별 순위 - Response
     */
    public ResponseDeptRankingPage getDeptRankingResponse(String performanceMonth, String orgLevel) {
        ResponseDeptRankingPage response = new ResponseDeptRankingPage();
        try {
            List<Map<String, Object>> rankings = getDeptRanking(performanceMonth, orgLevel);
            List<DtoDeptRanking> dtoList = rankings.stream()
                    .map(map -> {
                        DtoDeptRanking dto = new DtoDeptRanking();
                        dto.setRank((Integer) map.getOrDefault("rank", null));
                        dto.setDeptCode((String) map.getOrDefault("deptCode", null));
                        dto.setDeptName((String) map.getOrDefault("deptName", null));
                        dto.setContractCount((Integer) map.getOrDefault("contractCount", null));
                        dto.setTotalPremium((Long) map.getOrDefault("totalPremium", null));
                        return dto;
                    })
                    .toList();
            response.setResult(true);
            response.setMessage("부서별 순위 조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("부서별 순위 조회 실패", e);
            response.setResult(false);
            response.setMessage("부서별 순위 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    /**
     * 보험사별 순위 - Response
     */
    public ResponseInsuranceRankingPage getInsuranceRankingResponse(String performanceMonth) {
        ResponseInsuranceRankingPage response = new ResponseInsuranceRankingPage();
        try {
            List<Map<String, Object>> rankings = getInsuranceRanking(performanceMonth);
            List<DtoInsuranceRanking> dtoList = rankings.stream()
                    .map(map -> {
                        DtoInsuranceRanking dto = new DtoInsuranceRanking();
                        dto.setRank((Integer) map.getOrDefault("rank", null));
                        dto.setInsuranceCompanyCode((String) map.getOrDefault("insuranceCompanyCode", null));
                        dto.setInsuranceCompanyName((String) map.getOrDefault("insuranceCompanyName", null));
                        dto.setContractCount((Integer) map.getOrDefault("contractCount", null));
                        dto.setTotalPremium((Long) map.getOrDefault("totalPremium", null));
                        return dto;
                    })
                    .toList();
            response.setResult(true);
            response.setMessage("보험사별 순위 조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("보험사별 순위 조회 실패", e);
            response.setResult(false);
            response.setMessage("보험사별 순위 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    /**
     * 월별 실적 - Response
     */
    public ResponseMonthlyPerformancePage getMonthlyPerformanceResponse(String org, String performanceMonthFrom,
                                                                       String performanceMonthTo) {
        ResponseMonthlyPerformancePage response = new ResponseMonthlyPerformancePage();
        try {
            List<Map<String, Object>> performances = getMonthlyPerformance(org, performanceMonthFrom, performanceMonthTo);
            List<DtoMonthlyPerformance> dtoList = performances.stream()
                    .map(map -> {
                        DtoMonthlyPerformance dto = new DtoMonthlyPerformance();
                        dto.setPerformanceMonth((String) map.getOrDefault("performanceMonth", null));
                        dto.setContractCount((Integer) map.getOrDefault("contractCount", null));
                        dto.setTotalPremium((Long) map.getOrDefault("totalPremium", null));
                        dto.setConversionPremium((Long) map.getOrDefault("conversionPremium", null));
                        return dto;
                    })
                    .toList();
            response.setResult(true);
            response.setMessage("월별 실적 조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("월별 실적 조회 실패", e);
            response.setResult(false);
            response.setMessage("월별 실적 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    /**
     * 영업일보(인별) - Response
     */
    public ResponseDailyReportByPersonPage getDailyReportByPersonResponse(String org,
                                                                          String contractDateFrom, String contractDateTo,
                                                                          String paymentMethod, String orgLevel,
                                                                          String contractType, String insurerType,
                                                                          String insurerCode, String employeeName,
                                                                          String includeSubOrg) {
        ResponseDailyReportByPersonPage response = new ResponseDailyReportByPersonPage();
        try {
            List<DtoDailyReportByPerson> list = getDailyReportByPerson(
                    org, contractDateFrom, contractDateTo, paymentMethod, orgLevel,
                    contractType, insurerType, insurerCode, employeeName, includeSubOrg);
            response.setResult(true);
            response.setMessage("영업일보(인별) 조회 성공");
            response.setContent(list);
            response.setTotalElements(list.size());
            response.setTotalPages(1);
            response.setSize(list.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("영업일보(인별) 조회 실패", e);
            response.setResult(false);
            response.setMessage("영업일보(인별) 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    /**
     * 영업일보(조직) - Response
     */
    public ResponseDailyReportByOrgPage getDailyReportByOrgResponse(String org,
                                                                     String contractDateFrom, String contractDateTo,
                                                                     String paymentMethod, String orgLevel,
                                                                     String contractType, String insurerType,
                                                                     String insurerCode, String employeeName,
                                                                     String includeSubOrg) {
        ResponseDailyReportByOrgPage response = new ResponseDailyReportByOrgPage();
        try {
            List<DtoDailyReportByOrg> list = getDailyReportByOrg(
                    org, contractDateFrom, contractDateTo, paymentMethod, orgLevel,
                    contractType, insurerType, insurerCode, employeeName, includeSubOrg);
            response.setResult(true);
            response.setMessage("영업일보(조직) 조회 성공");
            response.setContent(list);
            response.setTotalElements(list.size());
            response.setTotalPages(1);
            response.setSize(list.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("영업일보(조직) 조회 실패", e);
            response.setResult(false);
            response.setMessage("영업일보(조직) 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    /**
     * 영업일보 상세 - Response
     */
    public ResponseDailyReportDetailPage getDailyReportDetailResponse(String org,
                                                                      String contractDateFrom, String contractDateTo,
                                                                      String paymentMethod, String contractType,
                                                                      String insurerType, String insurerCode,
                                                                      String employeeName, String includeSubOrg) {
        ResponseDailyReportDetailPage response = new ResponseDailyReportDetailPage();
        try {
            List<DtoDailyReportDetail> list = getDailyReportDetail(
                    org, contractDateFrom, contractDateTo, paymentMethod,
                    contractType, insurerType, insurerCode, employeeName, includeSubOrg);
            response.setResult(true);
            response.setMessage("영업일보 상세 조회 성공");
            response.setContent(list);
            response.setTotalElements(list.size());
            response.setTotalPages(1);
            response.setSize(list.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("영업일보 상세 조회 실패", e);
            response.setResult(false);
            response.setMessage("영업일보 상세 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    /**
     * 실적 요약 - Response
     */
    public ResponsePerformanceSummary getPerformanceSummaryResponse(String org, String performanceMonth) {
        ResponsePerformanceSummary response = new ResponsePerformanceSummary();
        try {
            Map<String, Object> summary = getPerformanceSummary(org, performanceMonth);
            DtoPerformanceSummary dto = new DtoPerformanceSummary();
            dto.setTotalContractCount((Integer) summary.getOrDefault("totalContractCount", null));
            dto.setTotalPremium((Long) summary.getOrDefault("totalPremium", null));
            dto.setMonthlyAvgPremium((Long) summary.getOrDefault("monthlyAvgPremium", null));
            response.setResult(true);
            response.setMessage("실적 요약 조회 성공");
            response.setContent(dto);
        } catch (Exception e) {
            log.error("실적 요약 조회 실패", e);
            response.setResult(false);
            response.setMessage("실적 요약 조회 실패: " + e.getMessage());
        }
        return response;
    }
}
