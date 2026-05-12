package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto1_CommissionSummaryEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionSummaryEmployeePage;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionSummaryEmployeeQdslRepository;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingEmployeeMasterRepository;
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
    private final SyClosingEmployeeMasterRepository syClosingEmployeeMasterRepository;

    /**
     * 설계사별현황 - 업적년월 + 조직 필터로 수수료집계 조회
     */
    public List<CommissionSummaryEmployee> findByPerformanceMonth(
            String performanceMonth,
            String headquartersCode,
            String branchCode,
            String subBranchCode,
            String centerCode,
            String teamCode,
            String employeeCode) {

        if (employeeCode != null) {
            return commissionSummaryEmployeeRepository.findByPerformanceMonthAndEmployeeCode(performanceMonth, employeeCode);
        }
        if (teamCode != null) {
            return commissionSummaryEmployeeRepository.findByPerformanceMonthAndHeadquartersCodeAndBranchCodeAndSubBranchCodeAndCenterCodeAndTeamCode(
                    performanceMonth, headquartersCode, branchCode, subBranchCode, centerCode, teamCode);
        }
        if (centerCode != null) {
            return commissionSummaryEmployeeRepository.findByPerformanceMonthAndHeadquartersCodeAndBranchCodeAndSubBranchCodeAndCenterCode(
                    performanceMonth, headquartersCode, branchCode, subBranchCode, centerCode);
        }
        if (subBranchCode != null) {
            return commissionSummaryEmployeeRepository.findByPerformanceMonthAndHeadquartersCodeAndBranchCodeAndSubBranchCode(
                    performanceMonth, headquartersCode, branchCode, subBranchCode);
        }
        if (branchCode != null) {
            return commissionSummaryEmployeeRepository.findByPerformanceMonthAndHeadquartersCodeAndBranchCode(
                    performanceMonth, headquartersCode, branchCode);
        }
        if (headquartersCode != null) {
            return commissionSummaryEmployeeRepository.findByPerformanceMonthAndHeadquartersCode(performanceMonth, headquartersCode);
        }
        return commissionSummaryEmployeeRepository.findByPerformanceMonth(performanceMonth);
    }

    /**
     * 수수료내역조회(본인) - 사원코드 기준 기간별 수수료집계 조회
     */
    public List<CommissionSummaryEmployee> findPersonalHistory(String employeeCode, String startMonth, String endMonth) {
        if (startMonth != null && endMonth != null) {
            return commissionSummaryEmployeeRepository.findByEmployeeCodeAndPerformanceMonthBetween(employeeCode, startMonth, endMonth);
        }
        return commissionSummaryEmployeeRepository.findByEmployeeCode(employeeCode);
    }

    /**
     * 수수료내역조회(사업단) - 본부코드 기준 업적년월별 수수료집계 조회
     */
    public List<CommissionSummaryEmployee> findByHeadquarters(String performanceMonth, String headquartersCode) {
        return commissionSummaryEmployeeRepository.findByPerformanceMonthAndHeadquartersCode(performanceMonth, headquartersCode);
    }

    /**
     * 설계사별현황 / 수당명세서 - Response 래핑
     * activeOnly=true: SY_마감_사원마스터 최신월도 + 퇴직여부='F' 재직자만 반환 (수당명세서용)
     */
    public ResponseCommissionSummaryEmployeePage findByPerformanceMonthResponse(
            String performanceMonth,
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
                    performanceMonth, headquartersCode, branchCode, subBranchCode, centerCode, teamCode, employeeCode);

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
     * SY_마감_사원마스터에서 사원명/조직명 enrichment
     */
    private void enrichEmployeeNames(List<Dto1_CommissionSummaryEmployee> dtos) {
        if (dtos.isEmpty()) return;
        String latestMonth = getLatestClosingMonth();
        Set<String> empCodes = dtos.stream().map(Dto1_CommissionSummaryEmployee::getEmployeeCode).collect(Collectors.toSet());

        // 2000건씩 청크
        List<String> codeList = new ArrayList<>(empCodes);
        Map<String, SyClosingEmployeeMaster> empMap = new HashMap<>();
        for (int i = 0; i < codeList.size(); i += 2000) {
            List<String> chunk = codeList.subList(i, Math.min(i + 2000, codeList.size()));
            syClosingEmployeeMasterRepository.findByPerformanceMonthAndEmployeeCodeIn(latestMonth, chunk)
                    .forEach(e -> empMap.put(e.getEmployeeCode(), e));
        }

        for (Dto1_CommissionSummaryEmployee dto : dtos) {
            SyClosingEmployeeMaster emp = empMap.get(dto.getEmployeeCode());
            if (emp != null) {
                dto.setEmployeeName(emp.getEmployeeName());
                dto.setHeadquartersName(emp.getHeadquartersName());
                dto.setBranchName(emp.getSubBranchName()); // SY_마감 지점=subBranch
                dto.setSubBranchName(emp.getSubBranchName());
                dto.setCenterName(emp.getName()); // 센터명
                dto.setTeamName(emp.getTeamName());
                dto.setEmploymentStatus("F".equals(emp.getResignedYn()) ? "재직" : "퇴직");
            }
        }
    }

    /**
     * SY_마감_사원마스터 최신월도에서 퇴직여부='F'인 재직 사원코드 Set
     */
    private Set<String> getActiveEmployeeCodes() {
        // 최신 월도 조회: findAll 후 max performanceMonth
        List<SyClosingEmployeeMaster> all = syClosingEmployeeMasterRepository.findByPerformanceMonth(getLatestClosingMonth());
        return all.stream()
                .filter(e -> "F".equals(e.getResignedYn()))
                .map(SyClosingEmployeeMaster::getEmployeeCode)
                .collect(Collectors.toSet());
    }

    /**
     * SY_마감_사원마스터 최신 월도 조회
     */
    private String getLatestClosingMonth() {
        String maxMonth = syClosingEmployeeMasterRepository.findMaxPerformanceMonth();
        return maxMonth != null ? maxMonth : "202604";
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
