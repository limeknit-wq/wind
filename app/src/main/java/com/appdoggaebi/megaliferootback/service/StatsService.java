package com.appdoggaebi.megaliferootback.service;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployee;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionSummaryEmployeeRepository;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.appdoggaebi.megaliferootback.contract.repository.ContractMasterRepository;
import com.appdoggaebi.megaliferootback.domain.dto.*;
import com.appdoggaebi.megaliferootback.domain.response.*;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class StatsService {

    private final ContractMasterRepository contractMasterRepository;
    private final EmployeeRepository employeeRepository;
    private final CommissionSummaryEmployeeRepository commissionSummaryEmployeeRepository;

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
