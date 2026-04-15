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
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeRepository;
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

    /** 조정환산액 계산: 환산보험료 × 조정율 (ContractMaster) */
    private long calcAdjustedConverted(List<CommissionDetailEmployee> details,
                                        Map<String, ContractMaster> contractMap) {
        long total = 0L;
        for (CommissionDetailEmployee d : details) {
            long converted = d.getConvertedPremium() != null ? d.getConvertedPremium() : 0L;
            ContractMaster cm = contractMap.get(d.getPolicyNumber());
            double rate = (cm != null && cm.getAdjustmentRate() != null) ? cm.getAdjustmentRate() : 1.0;
            total += (long) (converted * rate);
        }
        return total;
    }

    /** Employee 조직계층 → 조직명 문자열 */
    private String buildOrgName(Employee emp) {
        if (emp == null) return null;
        StringBuilder sb = new StringBuilder();
        if (emp.getHeadquartersCode() != null && !emp.getHeadquartersCode().isEmpty())
            sb.append(emp.getHeadquartersCode());
        if (emp.getBranchCode() != null && !emp.getBranchCode().isEmpty()) {
            if (sb.length() > 0) sb.append(">");
            sb.append(emp.getBranchCode());
        }
        if (emp.getSubBranchCode() != null && !emp.getSubBranchCode().isEmpty()) {
            if (sb.length() > 0) sb.append(">");
            sb.append(emp.getSubBranchCode());
        }
        if (emp.getTeamCode() != null && !emp.getTeamCode().isEmpty()) {
            if (sb.length() > 0) sb.append(">");
            sb.append(emp.getTeamCode());
        }
        return sb.length() > 0 ? sb.toString() : null;
    }

    /** org 필터 매칭 (본부,사업단,지사,지점 순서) */
    private boolean matchOrgFilter(Employee emp, String[] orgParts) {
        if (emp == null || orgParts == null || orgParts.length == 0) return true;
        if (orgParts.length >= 1 && !orgParts[0].isEmpty()) {
            if (!orgParts[0].equals(emp.getHeadquartersCode())) return false;
        }
        if (orgParts.length >= 2 && !orgParts[1].isEmpty()) {
            if (!orgParts[1].equals(emp.getBusinessUnitCode())) return false;
        }
        if (orgParts.length >= 3 && !orgParts[2].isEmpty()) {
            if (!orgParts[2].equals(emp.getBranchCode())) return false;
        }
        if (orgParts.length >= 4 && !orgParts[3].isEmpty()) {
            if (!orgParts[3].equals(emp.getSubBranchCode())) return false;
        }
        return true;
    }

    /**
     * 영업일보(인별) - By Person
     * CommissionSummaryEmployee + CommissionDetailEmployee + Employee + ContractMaster 조인
     */
    public List<DtoDailyReportByPerson> getDailyReportByPerson(String employeeNo, String org,
                                                                String contractDateFrom, String contractDateTo,
                                                                String category, String closingYn, String prevOrgOnly) {
        log.debug("getDailyReportByPerson - empNo: {}, org: {}, from: {}, to: {}, category: {}, closing: {}, prevOrgOnly: {}",
                employeeNo, org, contractDateFrom, contractDateTo, category, closingYn, prevOrgOnly);

        // 1. 날짜 → 업적년월 변환
        String perfMonth = toPerformanceMonth(contractDateFrom);
        if (perfMonth == null) return List.of();

        // 2. 수수료집계_사원 조회
        List<CommissionSummaryEmployee> summaries = commissionSummaryEmployeeRepository.findByPerformanceMonth(perfMonth);

        // 사번 필터
        if (employeeNo != null && !employeeNo.isEmpty()) {
            summaries = summaries.stream()
                    .filter(s -> employeeNo.equals(s.getEmployeeCode()))
                    .toList();
        }
        if (summaries.isEmpty()) return List.of();

        // 3. 수수료상세_사원 조회 (환산보험료 용도)
        List<CommissionDetailEmployee> allDetails = commissionDetailEmployeeRepository.findByPerformanceMonth(perfMonth);

        // 4. 사원마스터 조회
        Set<String> empCodes = summaries.stream()
                .map(CommissionSummaryEmployee::getEmployeeCode)
                .collect(Collectors.toSet());
        Map<String, Employee> empMap = employeeRepository.findAllById(empCodes).stream()
                .collect(Collectors.toMap(Employee::getEmployeeCode, e -> e, (a, b) -> a));

        // 5. 상세 그룹핑 (사원별)
        Map<String, List<CommissionDetailEmployee>> detailsByEmp = allDetails.stream()
                .filter(d -> empCodes.contains(d.getEmployeeCode()))
                .collect(Collectors.groupingBy(CommissionDetailEmployee::getEmployeeCode));

        // 6. 계약마스터 조회 (조정율 용도)
        Set<String> policyNos = allDetails.stream()
                .filter(d -> empCodes.contains(d.getEmployeeCode()))
                .map(CommissionDetailEmployee::getPolicyNumber)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        Map<String, ContractMaster> contractMap = new HashMap<>();
        for (String pn : policyNos) {
            List<ContractMaster> cms = contractMasterRepository.findByPolicyNumber(pn);
            if (!cms.isEmpty()) contractMap.put(pn, cms.get(0));
        }

        // 7. 집계별 그룹핑 → DTO 변환
        Map<String, List<CommissionSummaryEmployee>> summsByEmp = summaries.stream()
                .collect(Collectors.groupingBy(CommissionSummaryEmployee::getEmployeeCode));

        List<DtoDailyReportByPerson> result = new ArrayList<>();
        for (Map.Entry<String, List<CommissionSummaryEmployee>> entry : summsByEmp.entrySet()) {
            String empCode = entry.getKey();
            List<CommissionSummaryEmployee> empSumms = entry.getValue();
            Employee emp = empMap.get(empCode);
            List<CommissionDetailEmployee> empDetails = detailsByEmp.getOrDefault(empCode, List.of());

            DtoDailyReportByPerson dto = new DtoDailyReportByPerson();
            dto.setEmployeeNo(empCode);
            dto.setEmployeeName(emp != null ? emp.getEmployeeName() : null);
            dto.setStoreCode(emp != null ? emp.getStoreCode() : null);
            dto.setOrgName(buildOrgName(emp));
            dto.setSalaryType(emp != null ? emp.getJobGroupCode() : null);
            dto.setAppointDate(emp != null ? emp.getCommissionDate() : null);
            dto.setConvertedMonths(emp != null ? calcConvertedMonths(emp.getCommissionDate()) : null);

            // 수금 (신계약) - from 집계
            int collCount = empSumms.stream()
                    .mapToInt(s -> s.getNewContractCount() != null ? s.getNewContractCount() : 0).sum();
            long collPremium = empSumms.stream()
                    .mapToLong(s -> s.getNewContractPremium() != null ? s.getNewContractPremium() : 0L).sum();
            dto.setCollectionCount(collCount);
            dto.setCollectionPremium(collPremium);

            // 수금 환산보험료 - from 상세 (commissionType에 "유지" 미포함)
            List<CommissionDetailEmployee> collDetails = empDetails.stream()
                    .filter(d -> d.getCommissionType() == null || !d.getCommissionType().contains("유지"))
                    .toList();
            long collConverted = collDetails.stream()
                    .mapToLong(d -> d.getConvertedPremium() != null ? d.getConvertedPremium() : 0L).sum();
            dto.setCollectionConvertedPremium(collConverted);
            dto.setCollectionAdjustedConverted(calcAdjustedConverted(collDetails, contractMap));

            // 유지 - from 집계
            int maintCount = empSumms.stream()
                    .mapToInt(s -> s.getMaintenanceContractCount() != null ? s.getMaintenanceContractCount() : 0).sum();
            long maintPremium = empSumms.stream()
                    .mapToLong(s -> s.getMaintenanceContractPremium() != null ? s.getMaintenanceContractPremium() : 0L).sum();
            dto.setMaintenanceCount(maintCount);
            dto.setMaintenancePremium(maintPremium);

            // 유지 환산보험료 - from 상세 (commissionType에 "유지" 포함)
            List<CommissionDetailEmployee> maintDetails = empDetails.stream()
                    .filter(d -> d.getCommissionType() != null && d.getCommissionType().contains("유지"))
                    .toList();
            long maintConverted = maintDetails.stream()
                    .mapToLong(d -> d.getConvertedPremium() != null ? d.getConvertedPremium() : 0L).sum();
            dto.setMaintenanceConvertedPremium(maintConverted);
            dto.setMaintenanceAdjustedConverted(calcAdjustedConverted(maintDetails, contractMap));

            // 합산
            dto.setTotalConvertedPremium(collConverted + maintConverted);
            dto.setTotalAdjustedConverted(
                    (dto.getCollectionAdjustedConverted() != null ? dto.getCollectionAdjustedConverted() : 0L)
                  + (dto.getMaintenanceAdjustedConverted() != null ? dto.getMaintenanceAdjustedConverted() : 0L));

            result.add(dto);
        }

        // org 필터 적용
        if (org != null && !org.isEmpty()) {
            String[] orgParts = org.split(",");
            result = result.stream().filter(dto -> {
                Employee emp = empMap.get(dto.getEmployeeNo());
                return matchOrgFilter(emp, orgParts);
            }).toList();
        }

        return result.stream()
                .sorted(Comparator.comparing(DtoDailyReportByPerson::getStoreCode,
                        Comparator.nullsLast(Comparator.naturalOrder())))
                .collect(Collectors.toList());
    }

    /**
     * 영업일보(조직) - By Organization
     * getDailyReportByPerson 결과를 storeCode 기준 집계
     */
    public List<DtoDailyReportByOrg> getDailyReportByOrg(String employeeNo, String org,
                                                          String contractDateFrom, String contractDateTo,
                                                          String category, String closingYn, String prevOrgOnly) {
        log.debug("getDailyReportByOrg - empNo: {}, org: {}, from: {}, to: {}, category: {}, closing: {}, prevOrgOnly: {}",
                employeeNo, org, contractDateFrom, contractDateTo, category, closingYn, prevOrgOnly);

        // 인별 데이터 조회 후 조직별 집계
        List<DtoDailyReportByPerson> personData = getDailyReportByPerson(
                employeeNo, org, contractDateFrom, contractDateTo, category, closingYn, prevOrgOnly);

        // storeCode 기준 그룹핑
        Map<String, List<DtoDailyReportByPerson>> grouped = personData.stream()
                .collect(Collectors.groupingBy(p -> p.getStoreCode() != null ? p.getStoreCode() : ""));

        return grouped.entrySet().stream()
                .map(entry -> {
                    DtoDailyReportByOrg dto = new DtoDailyReportByOrg();
                    dto.setStoreCode(entry.getKey());
                    List<DtoDailyReportByPerson> members = entry.getValue();

                    // 조직명: 첫 번째 인원의 orgName 사용
                    dto.setOrgName(members.isEmpty() ? null : members.get(0).getOrgName());

                    // 인원수
                    dto.setHeadCount(members.size());

                    // 수금 합산
                    dto.setCollectionCount(members.stream()
                            .mapToInt(p -> p.getCollectionCount() != null ? p.getCollectionCount() : 0).sum());
                    dto.setCollectionPremium(members.stream()
                            .mapToLong(p -> p.getCollectionPremium() != null ? p.getCollectionPremium() : 0L).sum());
                    dto.setCollectionConvertedPremium(members.stream()
                            .mapToLong(p -> p.getCollectionConvertedPremium() != null ? p.getCollectionConvertedPremium() : 0L).sum());
                    dto.setCollectionAdjustedConverted(members.stream()
                            .mapToLong(p -> p.getCollectionAdjustedConverted() != null ? p.getCollectionAdjustedConverted() : 0L).sum());

                    // 유지 합산
                    dto.setMaintenanceCount(members.stream()
                            .mapToInt(p -> p.getMaintenanceCount() != null ? p.getMaintenanceCount() : 0).sum());
                    dto.setMaintenancePremium(members.stream()
                            .mapToLong(p -> p.getMaintenancePremium() != null ? p.getMaintenancePremium() : 0L).sum());
                    dto.setMaintenanceConvertedPremium(members.stream()
                            .mapToLong(p -> p.getMaintenanceConvertedPremium() != null ? p.getMaintenanceConvertedPremium() : 0L).sum());
                    dto.setMaintenanceAdjustedConverted(members.stream()
                            .mapToLong(p -> p.getMaintenanceAdjustedConverted() != null ? p.getMaintenanceAdjustedConverted() : 0L).sum());

                    // 합산
                    dto.setTotalConvertedPremium(
                            (dto.getCollectionConvertedPremium() != null ? dto.getCollectionConvertedPremium() : 0L)
                          + (dto.getMaintenanceConvertedPremium() != null ? dto.getMaintenanceConvertedPremium() : 0L));
                    dto.setTotalAdjustedConverted(
                            (dto.getCollectionAdjustedConverted() != null ? dto.getCollectionAdjustedConverted() : 0L)
                          + (dto.getMaintenanceAdjustedConverted() != null ? dto.getMaintenanceAdjustedConverted() : 0L));

                    return dto;
                })
                .sorted(Comparator.comparing(DtoDailyReportByOrg::getStoreCode,
                        Comparator.nullsLast(Comparator.naturalOrder())))
                .collect(Collectors.toList());
    }

    /**
     * 영업일보 상세 - Detail (lower table)
     * CommissionDetailEmployee + Employee + ContractMaster 조인
     */
    public List<DtoDailyReportDetail> getDailyReportDetail(String employeeNo, String org,
                                                            String contractDateFrom, String contractDateTo,
                                                            String category, String closingYn) {
        log.debug("getDailyReportDetail - empNo: {}, org: {}, from: {}, to: {}, category: {}, closing: {}",
                employeeNo, org, contractDateFrom, contractDateTo, category, closingYn);

        // 1. 업적년월 변환
        String perfMonth = toPerformanceMonth(contractDateFrom);
        if (perfMonth == null) return List.of();

        // 2. 수수료상세_사원 조회
        List<CommissionDetailEmployee> details = commissionDetailEmployeeRepository.findByPerformanceMonth(perfMonth);

        // 사번 필터
        if (employeeNo != null && !employeeNo.isEmpty()) {
            details = details.stream()
                    .filter(d -> employeeNo.equals(d.getEmployeeCode()))
                    .toList();
        }

        // 3. 사원마스터 조회
        Set<String> empCodes = details.stream()
                .map(CommissionDetailEmployee::getEmployeeCode)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        // 수금사원코드도 포함
        Set<String> collEmpCodes = details.stream()
                .map(CommissionDetailEmployee::getCollectionEmployeeCode)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        Set<String> allEmpCodes = new HashSet<>(empCodes);
        allEmpCodes.addAll(collEmpCodes);
        Map<String, Employee> empMap = employeeRepository.findAllById(allEmpCodes).stream()
                .collect(Collectors.toMap(Employee::getEmployeeCode, e -> e, (a, b) -> a));

        // 4. 계약마스터 조회 (만기일자, 월납환산P, 조정율)
        Set<String> policyNos = details.stream()
                .map(CommissionDetailEmployee::getPolicyNumber)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        Map<String, ContractMaster> contractMap = new HashMap<>();
        for (String pn : policyNos) {
            List<ContractMaster> cms = contractMasterRepository.findByPolicyNumber(pn);
            if (!cms.isEmpty()) contractMap.put(pn, cms.get(0));
        }

        // org 필터
        if (org != null && !org.isEmpty()) {
            String[] orgParts = org.split(",");
            details = details.stream().filter(d -> {
                Employee emp = empMap.get(d.getEmployeeCode());
                return matchOrgFilter(emp, orgParts);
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
    public ResponseDailyReportByPersonPage getDailyReportByPersonResponse(String employeeNo, String org,
                                                                          String contractDateFrom, String contractDateTo,
                                                                          String category, String closingYn, String prevOrgOnly) {
        ResponseDailyReportByPersonPage response = new ResponseDailyReportByPersonPage();
        try {
            List<DtoDailyReportByPerson> list = getDailyReportByPerson(
                    employeeNo, org, contractDateFrom, contractDateTo, category, closingYn, prevOrgOnly);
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
    public ResponseDailyReportByOrgPage getDailyReportByOrgResponse(String employeeNo, String org,
                                                                     String contractDateFrom, String contractDateTo,
                                                                     String category, String closingYn, String prevOrgOnly) {
        ResponseDailyReportByOrgPage response = new ResponseDailyReportByOrgPage();
        try {
            List<DtoDailyReportByOrg> list = getDailyReportByOrg(
                    employeeNo, org, contractDateFrom, contractDateTo, category, closingYn, prevOrgOnly);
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
    public ResponseDailyReportDetailPage getDailyReportDetailResponse(String employeeNo, String org,
                                                                      String contractDateFrom, String contractDateTo,
                                                                      String category, String closingYn) {
        ResponseDailyReportDetailPage response = new ResponseDailyReportDetailPage();
        try {
            List<DtoDailyReportDetail> list = getDailyReportDetail(
                    employeeNo, org, contractDateFrom, contractDateTo, category, closingYn);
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
