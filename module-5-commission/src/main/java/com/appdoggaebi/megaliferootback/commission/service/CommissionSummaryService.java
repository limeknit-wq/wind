package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto1_CommissionSummaryEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionSummaryEmployeePage;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionSummaryEmployeeQdslRepository;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CommissionSummaryService {

    private final CommissionSummaryEmployeeQdslRepository commissionSummaryEmployeeRepository;
    private final ClosingDataCacheService closingDataCacheService;

    /**
     * 설계사별현황 - 업적년월 + 조직 필터로 수수료집계 조회
     * performanceMonthTo가 있으면 범위 조회 (performanceMonth ~ performanceMonthTo)
     */
    public List<CommissionSummaryEmployee> findByPerformanceMonth(
            String performanceMonth,
            String performanceMonthTo,
            String headquartersCode,
            String branchCode,
            String subBranchCode,
            String centerCode,
            String teamCode,
            String employeeCode) {

        if (performanceMonthTo != null && !performanceMonthTo.isEmpty()
                && !performanceMonthTo.equals(performanceMonth)) {
            return commissionSummaryEmployeeRepository.searchByRange(
                    performanceMonth, performanceMonthTo,
                    employeeCode, headquartersCode, branchCode, subBranchCode, centerCode, teamCode);
        }
        return commissionSummaryEmployeeRepository.search(
                performanceMonth, employeeCode, headquartersCode, branchCode, subBranchCode, centerCode, teamCode);
    }

    /**
     * 수수료내역조회(본인) - 사원코드 기준 기간별 수수료집계 조회
     */
    public List<CommissionSummaryEmployee> findPersonalHistory(String employeeCode, String startMonth, String endMonth) {
        if (startMonth != null && endMonth != null) {
            return commissionSummaryEmployeeRepository.searchByRange(employeeCode, startMonth, endMonth);
        }
        return commissionSummaryEmployeeRepository.search(null, employeeCode, null, null, null, null, null);
    }

    /**
     * 수수료내역조회(사업단) - 본부코드 기준 업적년월별 수수료집계 조회
     */
    public List<CommissionSummaryEmployee> findByHeadquarters(String performanceMonth, String headquartersCode) {
        return commissionSummaryEmployeeRepository.search(performanceMonth, null, headquartersCode, null, null, null, null);
    }

    /**
     * 설계사별현황 / 수당명세서 - Response 래핑
     * activeOnly=true: SY_마감_사원마스터 최신월도 + 퇴직여부='F' 재직자만 반환 (수당명세서용)
     * 주의: activeOnly는 Java 필터 유지 — 재직 사원코드 8000+건이 MSSQL IN절 2100 제한 초과,
     *       DB 4청크 쿼리(34초) < Java 필터(1초) 이므로 정당한 예외
     */
    public ResponseCommissionSummaryEmployeePage findByPerformanceMonthResponse(
            String performanceMonth,
            String performanceMonthTo,
            String headquartersCode,
            String branchCode,
            String subBranchCode,
            String centerCode,
            String teamCode,
            String employeeCode,
            boolean activeOnly,
            int page,
            int size) {

        ResponseCommissionSummaryEmployeePage response = new ResponseCommissionSummaryEmployeePage();
        try {
            List<CommissionSummaryEmployee> results = findByPerformanceMonth(
                    performanceMonth, performanceMonthTo, headquartersCode, branchCode, subBranchCode, centerCode, teamCode, employeeCode);

            // activeOnly: Java 필터 (MSSQL IN절 2100 제한 예외 — 8000+ 재직코드)
            if (activeOnly) {
                Set<String> activeEmployeeCodes = getActiveEmployeeCodes();
                results = results.stream()
                        .filter(s -> activeEmployeeCodes.contains(s.getEmployeeCode()))
                        .collect(Collectors.toList());
            }

            List<Dto1_CommissionSummaryEmployee> dtos = results.stream()
                    .map(Dto1_CommissionSummaryEmployee::new).toList();

            // SY_마감_사원마스터에서 사원명/조직명 enrichment
            enrichEmployeeNames(dtos);

            int totalElements = dtos.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            log.error("수수료집계 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * SY_마감_사원마스터에서 사원명/조직명 enrichment — 캐시 사용
     */
    private void enrichEmployeeNames(List<Dto1_CommissionSummaryEmployee> dtos) {
        if (dtos.isEmpty()) return;
        Map<String, SyClosingEmployeeMaster> empMap = closingDataCacheService.getEmployeeMap();
        for (Dto1_CommissionSummaryEmployee dto : dtos) {
            SyClosingEmployeeMaster emp = empMap.get(dto.getEmployeeCode());
            if (emp != null) {
                dto.setEmployeeName(emp.getEmployeeName());
                dto.setHeadquartersName(emp.getHeadquartersName());
                dto.setBranchName(emp.getSubBranchName());
                dto.setSubBranchName(emp.getSubBranchName());
                dto.setCenterName(emp.getName());
                dto.setTeamName(emp.getTeamName());
                dto.setEmploymentStatus("F".equals(emp.getResignedYn()) ? "재직" : "퇴직");
            }
        }
    }

    /**
     * 최신월도 기준 재직 사원코드 Set — 캐시 사용
     */
    private Set<String> getActiveEmployeeCodes() {
        Map<String, SyClosingEmployeeMaster> empMap = closingDataCacheService.getEmployeeMap();
        return empMap.values().stream()
                .filter(e -> {
                    String yn = e.getResignedYn();
                    return !"Y".equals(yn) && !"T".equals(yn);
                })
                .map(SyClosingEmployeeMaster::getEmployeeCode)
                .collect(Collectors.toSet());
    }

    /**
     * 수수료내역조회(본인) - Response 래핑
     */
    public ResponseCommissionSummaryEmployeePage findPersonalHistoryResponse(String employeeCode, String startMonth, String endMonth, int page, int size) {
        ResponseCommissionSummaryEmployeePage response = new ResponseCommissionSummaryEmployeePage();
        try {
            List<Dto1_CommissionSummaryEmployee> dtos = findPersonalHistory(employeeCode, startMonth, endMonth)
                    .stream().map(Dto1_CommissionSummaryEmployee::new).toList();
            enrichEmployeeNames(dtos);
            int totalElements = dtos.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            log.error("개인 수수료 이력 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }
}
